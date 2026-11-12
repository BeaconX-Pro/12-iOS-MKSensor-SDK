//
//  MKBXSExportSummaryModel.h
//  MKBXPSeriesSlathf
//
//  Created by aa on 2026/11/12.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSExportSummaryModel : NSObject

/// 设备 MAC 地址
@property (nonatomic, copy, readonly) NSString *macAddress;

/// 采样间隔 (Unit: s)
@property (nonatomic, copy, readonly) NSString *samplingInterval;

/// 存储间隔 (Unit: s)
@property (nonatomic, copy, readonly) NSString *storageInterval;

/// 是否带湿度（内部从 ConnectManager 取）
@property (nonatomic, assign, readonly) BOOL hasHumidity;

/// 汇总信息字典：macAddress / samplingInterval / storageInterval / hasHumidity
@property (nonatomic, strong, readonly) NSDictionary *summaryInfo;

/// 串行读取 MAC / 采样间隔 / 存储间隔，完成后回调
- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
