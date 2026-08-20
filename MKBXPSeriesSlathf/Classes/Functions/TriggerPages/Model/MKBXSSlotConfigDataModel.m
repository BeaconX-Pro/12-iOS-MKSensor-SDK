//
//  MKBXSSlotConfigDataModel.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/18.
//  Copyright © 2022 aadyx2007@163.com. All rights reserved.
//

#import "MKBXSSlotConfigDataModel.h"

#import "MKMacroDefines.h"

#import "MKBXSInterface.h"
#import "MKBXSInterface+MKBXSConfig.h"

@interface MKBXSSlotConfigDataModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

/// 三个通道的广播类型列表
@property (nonatomic, strong)NSArray<NSString *> *slotTypeList;

@end

@implementation MKBXSSlotConfigDataModel

#pragma mark - public method
- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self readSlotTypeList]) {
            [self operationFailedBlockWithMsg:@"Read Slot Type List Error" block:failedBlock];
            return;
        }
        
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
        
        // 如果要配置为 No Data，需要检查是否会导致三个通道全部为 No Data
        if (self.slotType == bxs_slotType_null) {
            if (![self canConfigNoData]) {
                [self operationFailedBlockWithMsg:@"At least one channel must have valid data" block:failedBlock];
                return;
            }
        }
        
        if (self.slotType == bxs_slotType_tlm) {
            //TLM
            if (![self configTLM]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
                return;
            }
        }else if (self.slotType == bxs_slotType_uid) {
            if (![self configUID]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
                return;
            }
        }else if (self.slotType == bxs_slotType_url) {
            if (![self configURL]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
                return;
            }
        }else if (self.slotType == bxs_slotType_beacon) {
            if (![self configBeacon]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
                return;
            }
        }else if (self.slotType == bxs_slotType_sensorInfo) {
            if (![self configSensorInfo]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
                return;
            }
        }else if (self.slotType == bxs_slotType_null) {
            if (![self configNoData]) {
                [self operationFailedBlockWithMsg:@"Config Slot Data Error" block:failedBlock];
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

#pragma mark - interface
- (BOOL)readSlotTypeList {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readSlotTypeWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.slotTypeList = returnData[@"result"][@"slotList"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readSlotDatas {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readSlotDataWithIndex:self.index sucBlock:^(id  _Nonnull returnData) {
        success = YES;
        [self updateSlotDatas:returnData[@"result"]];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configTLM {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotTLMWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configUID {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotUIDWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] namespaceID:self.namespaceID instanceID:self.instanceID sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configURL {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotURLWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] urlType:self.urlType urlContent:self.urlContent sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configBeacon {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotBeaconWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] major:[self.major integerValue] minor:[self.minor integerValue] uuid:self.uuid sucBlock:^{
        success = YES;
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

- (BOOL)configNoData {
    __block BOOL success = NO;
    [MKBXSInterface bxs_configSlotNoDataWithIndex:self.index type:mk_bxs_slotDataType_slotData advParams:[self currentContentParam] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private method
- (BOOL)canConfigNoData {
    if (!ValidArray(self.slotTypeList) || self.slotTypeList.count < 3) {
        return NO;
    }
    
    // 统计另外两个通道中 No Data (ff) 的数量
    NSInteger otherNoDataCount = 0;
    for (NSInteger i = 0; i < self.slotTypeList.count; i++) {
        if (i == self.index) {
            continue;  // 跳过当前通道
        }
        NSString *type = self.slotTypeList[i];
        if ([type isEqualToString:@"ff"]) {
            otherNoDataCount++;
        }
    }
    
    // 如果另外两个通道都是 No Data，则当前通道不能再配置为 No Data
    if (otherNoDataCount >= 2) {
        return NO;
    }
    
    return YES;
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
        _readQueue = dispatch_queue_create("slotParamsQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
