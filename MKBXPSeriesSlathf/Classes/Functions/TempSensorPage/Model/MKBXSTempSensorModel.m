//
//  MKBXSTempSensorModel.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/29.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKBXSTempSensorModel.h"

#import "MKMacroDefines.h"

#import "MKBXSConnectManager.h"

#import "MKBXSInterface.h"
#import "MKBXSInterface+MKBXSConfig.h"

@interface MKBXSTempSensorModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@property (nonatomic, assign, readwrite)BOOL supportAdvancedFeatures;

@end

@implementation MKBXSTempSensorModel

- (instancetype)init {
    if (self = [super init]) {
        _supportAdvancedFeatures = [self checkAdvancedFeaturesSupport];
    }
    return self;
}

#pragma mark - public method
- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        
        if (![self readSamplingInterval]) {
            [self operationFailedBlockWithMsg:@"Read Sampling Interval Error" block:failedBlock];
            return;
        }
        
        if (![self readStoreParams]) {
            [self operationFailedBlockWithMsg:@"Read T&H Data Store Error" block:failedBlock];
            return;
        }
        
        if (![self readDeviceTime]) {
            [self operationFailedBlockWithMsg:@"Read Device Time Error" block:failedBlock];
            return;
        }
        
        // 如果支持高级功能，读取温度触发参数、触发次数、存储延时
        if (self.supportAdvancedFeatures) {
            if (![self readTemperatureTrigger]) {
                [self operationFailedBlockWithMsg:@"Read Temperature Trigger Error" block:failedBlock];
                return;
            }
            
            if (![self readTemperatureTriggerCount]) {
                [self operationFailedBlockWithMsg:@"Read Temperature Trigger Count Error" block:failedBlock];
                return;
            }
            
            if (![self readStorageStartDelay]) {
                [self operationFailedBlockWithMsg:@"Read Storage Start Delay Error" block:failedBlock];
                return;
            }
        }
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

- (void)configWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        
        if (![self configSamplingInterval]) {
            [self operationFailedBlockWithMsg:@"Config Sampling Interval Error" block:failedBlock];
            return;
        }
        
        if (![self configStoreParams]) {
            [self operationFailedBlockWithMsg:@"Config T&H Data Store Error" block:failedBlock];
            return;
        }
        
        // 如果支持高级功能，配置温度触发参数、存储延时
        if (self.supportAdvancedFeatures) {
            if (![self configTemperatureTrigger]) {
                [self operationFailedBlockWithMsg:@"Config Temperature Trigger Error" block:failedBlock];
                return;
            }
            
            if (![self configStorageStartDelay]) {
                [self operationFailedBlockWithMsg:@"Config Storage Start Delay Error" block:failedBlock];
                return;
            }
        }
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

- (void)clearTemperatureTriggerCountWithSucBlock:(void (^)(void))sucBlock
                                     failedBlock:(void (^)(NSError *error))failedBlock {
    if (!self.supportAdvancedFeatures) {
        [self operationFailedBlockWithMsg:@"Device does not support this feature" block:failedBlock];
        return;
    }
    dispatch_async(self.readQueue, ^{
        if (![self clearTriggerCount]) {
            [self operationFailedBlockWithMsg:@"Clear Temperature Trigger Count Error" block:failedBlock];
            return;
        }
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - interface

- (BOOL)readSamplingInterval {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readHTSamplingRateWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.samplingInterval = returnData[@"result"][@"samplingRate"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configSamplingInterval {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configTHSamplingRate:[self.samplingInterval integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readStoreParams {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readTHDataStoreParamsWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.dataStore = [returnData[@"result"][@"isOn"] boolValue];
        self.interval = returnData[@"result"][@"interval"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configStoreParams {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configTHDataStoreStatus:self.dataStore interval:[self.interval integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDeviceTime {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readDeviceUTCTimeWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:[returnData[@"result"][@"timestamp"] longLongValue]];
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
        self.deviceTime = [dateFormatter stringFromDate:date];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - 高级功能接口

- (BOOL)checkAdvancedFeaturesSupport {
    MKBXSDeviceType deviceType = [MKBXSConnectManager shared].deviceType;
    
    // BXP-S-A、BXP-S-E、S05T、DL002 支持高级功能
    // MKBXSDeviceType_Atmosic = 3 (BXP-S-A)
    // MKBXSDeviceType_Nordic = 4 (BXP-S-E)
    // MKBXSDeviceType_SLATHF_S05T = 1 (S05T)
    // MKBXSDeviceType_SLATHF_DL002 = 2 (DL002)
    if (deviceType == MKBXSDeviceType_Atmosic ||
        deviceType == MKBXSDeviceType_Nordic ||
        deviceType == MKBXSDeviceType_SLATHF_S05T ||
        deviceType == MKBXSDeviceType_SLATHF_DL002) {
        return YES;
    }
    
    return NO;
}

- (BOOL)readTemperatureTrigger {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readTemperatureTriggerWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.temperatureTriggerOn = [returnData[@"result"][@"isOn"] boolValue];
        self.maxTemperature = returnData[@"result"][@"maxTemperature"];
        self.minTemperature = returnData[@"result"][@"minTemperature"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configTemperatureTrigger {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configTemperatureTrigger:self.temperatureTriggerOn
                                  maxTemperature:[self.maxTemperature floatValue]
                                  minTemperature:[self.minTemperature floatValue]
                                        sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readTemperatureTriggerCount {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readTemperatureTriggerCountWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.temperatureTriggerCount = returnData[@"result"][@"count"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readStorageStartDelay {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readStorageStartDelayWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.storageStartDelay = returnData[@"result"][@"delay"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configStorageStartDelay {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configStorageStartDelay:[self.storageStartDelay integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)clearTriggerCount {
    __block BOOL success = NO;
    [MKBXSInterface bxs_clearTemperatureTriggerCountWithSucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private method
- (void)operationFailedBlockWithMsg:(NSString *)msg block:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        NSError *error = [[NSError alloc] initWithDomain:@"THSensor"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        block(error);
    });
}

#pragma mark - getter
- (dispatch_semaphore_t)semaphore {
    if (!_semaphore) {
        _semaphore = dispatch_semaphore_create(0);
    }
    return _semaphore;
}

- (dispatch_queue_t)readQueue {
    if (!_readQueue) {
        _readQueue = dispatch_queue_create("THSensorQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
