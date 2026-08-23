//
//  MKBXSAtmosicSlotConfigModel.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/23.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSAtmosicSlotConfigModel.h"

#import "MKMacroDefines.h"

#import "MKBXSInterface.h"
#import "MKBXSInterface+MKBXSConfig.h"

#import "MKBXSConnectManager.h"

@interface MKBXSAtmosicSlotConfigModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKBXSAtmosicSlotConfigModel

#pragma mark - public method
- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self readSlotDatas]) {
            [self operationFailedBlockWithMsg:@"Read Slot Datas Error" block:failedBlock];
            return;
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
        if (![self validParams]) {
            [self operationFailedBlockWithMsg:@"Params Error" block:failedBlock];
            return;
        }

        if (![self configSensorInfo]) {
            [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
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
- (BOOL)readSlotDatas {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readSlotDataWithIndex:self.index sucBlock:^(id  _Nonnull returnData) {
        success = YES;
        [self updateSlotDatas:returnData[@"result"]];
        self.slotType = bxs_slotType_sensorInfo;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configSensorInfo {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotSensorInfoWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] deviceName:self.deviceName tagID:self.tagID sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - override
- (NSInteger)getTxPowerValue:(NSString *)power {
    if ([power isEqualToString:@"-20dBm"]) return 0;
    if ([power isEqualToString:@"-10dBm"]) return 1;
    if ([power isEqualToString:@"-6dBm"])  return 2;
    if ([power isEqualToString:@"-4dBm"])  return 3;
    if ([power isEqualToString:@"-2dBm"])  return 4;
    if ([power isEqualToString:@"0dBm"])   return 5;
    if ([power isEqualToString:@"2dBm"])   return 6;
    if ([power isEqualToString:@"4dBm"])   return 7;
    return 0;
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
        _readQueue = dispatch_queue_create("atmosicSlotParamsQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
