//
//  MKBXSTempSensorModel.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/29.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSTempSensorModel : NSObject

/// 采样间隔 (Unit: s)
@property (nonatomic, copy)NSString *samplingInterval;

/// 设备时间
@property (nonatomic, copy)NSString *deviceTime;

/// 是否存储温湿度数据
@property (nonatomic, assign)BOOL dataStore;

/// 存储间隔 (Unit: s)
@property (nonatomic, copy)NSString *interval;

#pragma mark - 高级功能 (仅特定设备支持)

/// 温度存储启动延时 (Unit: Minutes)
@property (nonatomic, copy)NSString *storageStartDelay;

/// 温度异常检测开关
@property (nonatomic, assign)BOOL temperatureTriggerOn;

/// 最大温度阈值 (Unit: ℃)
@property (nonatomic, copy)NSString *maxTemperature;

/// 最小温度阈值 (Unit: ℃)
@property (nonatomic, copy)NSString *minTemperature;

/// 温度异常检测触发次数
@property (nonatomic, copy)NSString *temperatureTriggerCount;

/// 是否支持高级功能 (温度触发/延时/触发次数)
@property (nonatomic, assign, readonly)BOOL supportAdvancedFeatures;

- (void)readWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

/// 清除温度异常检测触发次数
- (void)clearTemperatureTriggerCountWithSucBlock:(void (^)(void))sucBlock
                                     failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
