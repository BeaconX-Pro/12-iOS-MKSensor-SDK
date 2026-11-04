//
//  MKBXSAtmosicDFUModule.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/24.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSAtmosicDFUModule.h"

#import <CoreBluetooth/CoreBluetooth.h>
#import <objc/runtime.h>
#import <unistd.h>

#import "MKMacroDefines.h"

#import "MKBXSCentralManager.h"

@import MKAtmosicDFUWapper;
@import blelib;

static NSString *const atmosicDfuDomain = @"com.moko.atmosicDfuDomain";

// MARK: - DFU Reboot 延时

/// OTA characteristic UUID（从 IOS_OTA_Log.txt 确认）
static NSString *const kMKBXSAtmosicOTACharcUUID = @"CB91B0D6-3080-DBFB-876B-407DB045E52B";

/// DFU 过程中是否需要延时 reboot
static BOOL gMKBXSDFUInProgress = NO;

/// reboot 命令: [0x51, 0x01]
static NSData *MKBXSRebootCommandData(void) {
    static NSData *cmdData = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        uint8_t bytes[] = {0x51, 0x01};
        cmdData = [NSData dataWithBytes:bytes length:sizeof(bytes)];
    });
    return cmdData;
}

/// CBPeripheral.writeValue 原始 IMP
typedef void (*MKWriteValueIMP)(id _Nonnull, SEL _Nonnull, NSData * _Nonnull, CBCharacteristic * _Nonnull, CBCharacteristicWriteType);
static MKWriteValueIMP gMKBXSOriginalWriteValueIMP = NULL;

/// 替换实现：检测 DFU 过程中发送到 OTA characteristic 的 reboot 命令，延时 1s
static void MKBXSDelayedWriteValueIMP(id _Nonnull self, SEL _Nonnull _cmd, NSData * _Nonnull data, CBCharacteristic * _Nonnull characteristic, CBCharacteristicWriteType type) {
    // 三条件精准过滤，命中才延时：
    // 1. DFU 正在进行
    // 2. 目标是 OTA characteristic
    // 3. 数据是 reboot 命令
    if (gMKBXSDFUInProgress
        && [characteristic.UUID.UUIDString caseInsensitiveCompare:kMKBXSAtmosicOTACharcUUID] == NSOrderedSame
        && [data isEqualToData:MKBXSRebootCommandData()]) {
        NSLog(@"[MKBXSAtmosicDFUModule] ✅ 拦截 DFU reboot 命令 → 延时 1s 后发送 (charc=%@, data=%@)",
              characteristic.UUID.UUIDString, data);
        // sleep 在此处执行（blelib 内部调用 writeValue 的线程不是主线程，不卡 UI）
        sleep(1);
    }
    if (gMKBXSOriginalWriteValueIMP) {
        gMKBXSOriginalWriteValueIMP(self, _cmd, data, characteristic, type);
    }
}

/// 在 +load 时 swizzle CBPeripheral.writeValue（系统 API，ObjC runtime 上一定存在）
static void MKBXSApplyRebootDelaySwizzle(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class cbPeripheralClass = NSClassFromString(@"CBPeripheral");
        if (!cbPeripheralClass) {
            NSLog(@"[MKBXSAtmosicDFUModule] ❌ swizzle 失败: CBPeripheral class not found");
            return;
        }
        SEL writeSel = NSSelectorFromString(@"writeValue:forCharacteristic:type:");
        Method m = class_getInstanceMethod(cbPeripheralClass, writeSel);
        if (!m) {
            NSLog(@"[MKBXSAtmosicDFUModule] ❌ swizzle 失败: writeValue:forCharacteristic:type: not found");
            return;
        }
        gMKBXSOriginalWriteValueIMP = (MKWriteValueIMP)method_getImplementation(m);
        if (!gMKBXSOriginalWriteValueIMP) {
            NSLog(@"[MKBXSAtmosicDFUModule] ❌ swizzle 失败: original IMP is NULL");
            return;
        }
        method_setImplementation(m, (IMP)MKBXSDelayedWriteValueIMP);
        NSLog(@"[MKBXSAtmosicDFUModule] ✅ swizzle 成功: CBPeripheral.writeValue → original IMP=%p", gMKBXSOriginalWriteValueIMP);
    });
}

@interface MKBXSAtmosicDFUModule ()

@property (nonatomic, strong)MKAtmosicDFUWapper *dfuWapper;

@end

@implementation MKBXSAtmosicDFUModule

+ (void)load {
    [super load];
    MKBXSApplyRebootDelaySwizzle();
}

- (void)dealloc {
    NSLog(@"MKBXSAtmosicDFUModule销毁");
    // 理论上 DFU 会先完成再 dealloc，但保险起见重置标记
    gMKBXSDFUInProgress = NO;
}

#pragma mark - public method
- (void)updateWithFileUrl:(NSString *)url
            progressBlock:(void (^)(CGFloat progress))progressBlock
                 sucBlock:(void (^)(void))sucBlock
              failedBlock:(void (^)(NSError *error))failedBlock {
    if (!ValidStr(url)) {
        [self operationFailedBlock:failedBlock msg:@"The url is invalid!"];
        return;
    }
    if ([MKBXSCentralManager shared].connectStatus != mk_bxs_centralConnectStatusConnected) {
        [self operationFailedBlock:failedBlock msg:@"Device is disconnected!"];
        return;
    }

    // 标记 DFU 开始 → swizzle 的 writeValue 才能精准过滤
    gMKBXSDFUInProgress = YES;

    CBPeripheral *peripheral = [MKBXSCentralManager shared].peripheral;
    NSString *deviceIdentifier = peripheral.identifier.UUIDString;
    [MKBXSCentralManager sharedDealloc];

    @weakify(self);
    self.dfuWapper = [[MKAtmosicDFUWapper alloc] init];
    [self.dfuWapper startOTAWithFilePath:url
                          deviceIdentifier:deviceIdentifier
                            progressBlock:progressBlock
                                 sucBlock:^{
                                     @strongify(self);
                                     gMKBXSDFUInProgress = NO;
                                     if (sucBlock) sucBlock();
                                 }
                              failedBlock:^(NSError * _Nonnull error) {
                                  @strongify(self);
                                  gMKBXSDFUInProgress = NO;
                                  if (failedBlock) failedBlock(error);
                              }];
}

#pragma mark - private method
- (void)operationFailedBlock:(void (^)(NSError *error))failedBlock msg:(NSString *)msg {
    moko_dispatch_main_safe(^{
        if (failedBlock) {
            NSError *error = [[NSError alloc] initWithDomain:atmosicDfuDomain
                                                        code:-999
                                                    userInfo:@{@"errorInfo":SafeStr(msg)}];
            failedBlock(error);
        }
    });
}

@end
