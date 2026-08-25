//
//  MKBXSAtmosicDFUModule.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/24.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSAtmosicDFUModule.h"

#import <CoreBluetooth/CoreBluetooth.h>

#import "MKMacroDefines.h"

#import "MKBXSCentralManager.h"

#import <MKAtmosicDFUWapper/MKAtmosicDFUWapper-Swift.h>

static NSString *const atmosicDfuDomain = @"com.moko.atmosicDfuDomain";

@interface MKBXSAtmosicDFUModule ()

@property (nonatomic, strong)MKAtmosicDFUWapper *dfuWapper;

@end

@implementation MKBXSAtmosicDFUModule

- (void)dealloc {
    NSLog(@"MKBXSAtmosicDFUModule销毁");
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

    CBPeripheral *peripheral = [MKBXSCentralManager shared].peripheral;
    NSString *deviceIdentifier = peripheral.identifier.UUIDString;
    [MKBXSCentralManager sharedDealloc];

    self.dfuWapper = [[MKAtmosicDFUWapper alloc] init];
    [self.dfuWapper startOTAWithFilePath:url
                          deviceIdentifier:deviceIdentifier
                            progressBlock:progressBlock
                                 sucBlock:sucBlock
                              failedBlock:failedBlock];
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
