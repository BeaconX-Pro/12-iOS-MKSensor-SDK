//
//  MKBXSExportSummaryModel.m
//  MKBXPSeriesSlathf
//
//  Created by aa on 2026/11/12.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSExportSummaryModel.h"

#import "MKMacroDefines.h"

#import "MKBXSConnectManager.h"
#import "MKBXSInterface.h"
#import "MKBXSInterface+MKBXSConfig.h"

@interface MKBXSExportSummaryModel ()

@property (nonatomic, copy, readwrite) NSString *macAddress;
@property (nonatomic, copy, readwrite) NSString *samplingInterval;
@property (nonatomic, copy, readwrite) NSString *storageInterval;
@property (nonatomic, assign, readwrite) BOOL hasHumidity;
@property (nonatomic, strong, readwrite) NSDictionary *summaryInfo;

@property (nonatomic, strong) dispatch_queue_t readQueue;
@property (nonatomic, strong) dispatch_semaphore_t semaphore;

@end

@implementation MKBXSExportSummaryModel

#pragma mark - public

- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    self.macAddress = [MKBXSConnectManager shared].macAddress ?: @"";
    self.samplingInterval = @"";
    self.storageInterval = @"";
    self.hasHumidity = ([MKBXSConnectManager shared].thSensorType == MKBXSTHSensorType_TH);

    dispatch_async(self.readQueue, ^{
        if (![self readSamplingInterval]) {
            [self operationFailedBlockWithMsg:@"Read Sampling Interval Error" block:failedBlock];
            return;
        }

        if (![self readStorageInterval]) {
            [self operationFailedBlockWithMsg:@"Read Storage Interval Error" block:failedBlock];
            return;
        }

        self.summaryInfo = @{
            @"macAddress": self.macAddress,
            @"samplingInterval": self.samplingInterval,
            @"storageInterval": self.storageInterval,
            @"hasHumidity": @(self.hasHumidity),
        };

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
        self.samplingInterval = returnData[@"result"][@"samplingRate"] ?: @"";
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readStorageInterval {
    __block BOOL success = NO;
    [MKBXSInterface bxs_readTHDataStoreParamsWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.storageInterval = returnData[@"result"][@"interval"] ?: @"";
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private

- (void)operationFailedBlockWithMsg:(NSString *)msg block:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        NSError *error = [[NSError alloc] initWithDomain:@"ExportSummaryModel"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        if (block) {
            block(error);
        }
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
        _readQueue = dispatch_queue_create("com.moko.bxs.ExportSummaryModel", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
