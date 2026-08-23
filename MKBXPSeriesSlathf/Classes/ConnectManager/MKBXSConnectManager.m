//
//  MKBXSConnectManager.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKBXSConnectManager.h"

#import <CoreBluetooth/CoreBluetooth.h>

#import "MKMacroDefines.h"

#import "MKBXSSDK.h"

@interface MKBXSConnectManager ()

@property (nonatomic, strong)dispatch_queue_t connectQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@property (nonatomic, assign)MKBXSDeviceType deviceType;

/// 0:No three-axis sensor
/// 1:SHT30/SHT31(温湿度)
/// 2:SHT40(温湿度)
/// 3:STS40(温度)
/// 4:SHT43(温湿度)
/// 5:GXHT40(温湿度)
/// 6:PT100(温度)
/// 7:NTC(温度)
@property (nonatomic, assign)NSInteger thStatus;

@property (nonatomic, assign)MKBXSTHSensorType thSensorType;

@property (nonatomic, copy)NSString *software;

@property (nonatomic, copy)NSString *macAddress;

@end

@implementation MKBXSConnectManager

+ (MKBXSConnectManager *)shared {
    static MKBXSConnectManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (!manager) {
            manager = [MKBXSConnectManager new];
        }
    });
    return manager;
}

- (void)connectDevice:(CBPeripheral *)peripheral
             password:(NSString *)password
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.connectQueue, ^{
        NSDictionary *dic = @{};
        if (ValidStr(password) && password.length <= 16) {
            //有密码登录
            dic = [self connectDevice:peripheral password:password];
            self.needPassword = YES;
            self.password = password;
        }else {
            //免密登录
            dic = [self connectDevice:peripheral];
            self.needPassword = NO;
            self.password = @"";
        }
         
        if (![dic[@"success"] boolValue]) {
            [self operationFailedMsg:dic[@"msg"] completeBlock:failedBlock];
            return ;
        }
        
        if (![self readSoftware]) {
            [self operationFailedMsg:@"Read Software Error" completeBlock:failedBlock];
            return;
        }
        
        // 根据 software 确定设备类型
        if (![self determineDeviceType]) {
            [self operationFailedMsg:@"Unknown Device Type" completeBlock:failedBlock];
            return;
        }
        
        if (![self readMacAddress]) {
            [self operationFailedMsg:@"Read Mac Address Error" completeBlock:failedBlock];
            return;
        }
        
        if (![self readTagIDFill]) {
            [self operationFailedMsg:@"Read Tag ID Auto Fill Error" completeBlock:failedBlock];
            return;
        }
        
        if (![self readHallSensorStatus]) {
            [self operationFailedMsg:@"Read Hall Sensor Error" completeBlock:failedBlock];
            return;
        }
        
        if (![self readResetByButton]) {
            [self operationFailedMsg:@"Read Reset By Button Error" completeBlock:failedBlock];
            return;
        }
        
        if (![self readSensorType]) {
            [self operationFailedMsg:@"Read sensor type Error" completeBlock:failedBlock];
            return;
        }
        
        if (![self configDate]) {
            [self operationFailedMsg:@"Config Date Error" completeBlock:failedBlock];
            return;
        }
        
        // 根据 thStatus 转换 thSensorType
        [self convertTHSensorType];
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - interface
- (NSDictionary *)connectDevice:(CBPeripheral *)peripheral password:(NSString *)password {
    __block NSDictionary *connectResult = @{};
    [[MKBXSCentralManager shared] connectPeripheral:peripheral password:password sucBlock:^(CBPeripheral * _Nonnull peripheral) {
        connectResult = @{
            @"success":@(YES),
        };
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        connectResult = @{
            @"success":@(NO),
            @"msg":SafeStr(error.userInfo[@"errorInfo"]),
        };
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return connectResult;
}

- (NSDictionary *)connectDevice:(CBPeripheral *)peripheral {
    __block NSDictionary *connectResult = @{};
    [[MKBXSCentralManager shared] connectPeripheral:peripheral sucBlock:^(CBPeripheral * _Nonnull peripheral) {
        connectResult = @{
            @"success":@(YES),
        };
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        connectResult = @{
            @"success":@(NO),
            @"msg":SafeStr(error.userInfo[@"errorInfo"]),
        };
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return connectResult;
}

- (BOOL)configDate {
    __block BOOL success = NO;
    NSDate *date = [NSDate date];
    [MKBXSInterface bxs_configDeviceTime:[date timeIntervalSince1970] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readSoftware {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readSoftwareWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.software = returnData[@"result"][@"software"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readMacAddress {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readMacAddressWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.macAddress = returnData[@"result"][@"macAddress"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readTagIDFill {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readTagIDAutofillStatusWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.tagIdAutoFill = [returnData[@"result"][@"isOn"] boolValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readHallSensorStatus {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readHallSensorStatusWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.hallStatus = [returnData[@"result"][@"isOn"] boolValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];

    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readResetByButton {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readResetDeviceByButtonStatusWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.resetByButton = [returnData[@"result"][@"isOn"] boolValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readSensorType {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readSensorTypeWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.accStatus = [returnData[@"result"][@"axis"] integerValue];
        self.thStatus = [returnData[@"result"][@"tempHumidity"] integerValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (NSInteger)readBoardType {
    __block NSInteger type = 0;
    [MKBXSInterface bxs_readDeviceBoardTypeWithSucBlock:^(id  _Nonnull returnData) {
        type = [returnData[@"result"][@"board"] integerValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return type;
}

- (BOOL)determineDeviceType {
    NSString *software = self.software;
    if (!ValidStr(software)) {
        return NO;
    }
    
    // 以 -A 结尾 → Atmosic
    if ([software hasSuffix:@"-A"]) {
        self.deviceType = MKBXSDeviceType_Atmosic;
        return YES;
    }
    
    // 以 -E 结尾 → Nordic
    if ([software hasSuffix:@"-E"]) {
        self.deviceType = MKBXSDeviceType_Nordic;
        return YES;
    }
    
    // 包含 SLATHF → 需要根据 boardType 区分
    if ([software rangeOfString:@"SLATHF"].location != NSNotFound) {
        NSInteger boardType = [self readBoardType];
        // boardType: 0/1/2/3/5 → SLATHF基线, 4 → S05T, 6 → DL002
        if (boardType == 4) {
            self.deviceType = MKBXSDeviceType_SLATHF_S05T;
        } else if (boardType == 6) {
            self.deviceType = MKBXSDeviceType_SLATHF_DL002;
        } else {
            // boardType: 0, 1, 2, 3, 5 以及其他未知值
            self.deviceType = MKBXSDeviceType_SLATHF;
        }
        return YES;
    }
    
    // 未知 software 格式
    return NO;
}

- (void)convertTHSensorType {
    if (self.thStatus == 1 || self.thStatus == 2 || self.thStatus == 4 || self.thStatus == 5) {
        self.thSensorType = MKBXSTHSensorType_TH;
        return;
    }
    if (self.thStatus == 3 || self.thStatus == 6 || self.thStatus == 7) {
        self.thSensorType = MKBXSTHSensorType_temperature;
        return;
    }
    self.thSensorType = MKBXSTHSensorType_None;
}

#pragma mark - private method
- (void)operationFailedMsg:(NSString *)msg completeBlock:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        [[MKBXSCentralManager shared] disconnect];
        if (block) {
            NSError *error = [[NSError alloc] initWithDomain:@"connectDevice"
                                                        code:-999
                                                    userInfo:@{@"errorInfo":SafeStr(msg)}];
            block(error);
        }
    });
}

#pragma mark - getter
- (dispatch_queue_t)connectQueue {
    if (!_connectQueue) {
        _connectQueue = dispatch_queue_create("com.moko.connectQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _connectQueue;
}

- (dispatch_semaphore_t)semaphore {
    if (!_semaphore) {
        _semaphore = dispatch_semaphore_create(0);
    }
    return _semaphore;
}

@end
