//
//  MKBXSExcelManager.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2025/2/26.
//  Copyright © 2025 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSExcelManager : NSObject

/// 导出温湿度数据到 Excel
/// Sheet1: Logger Data Records — 原始数据
/// Sheet2: Logger Summary — 汇总统计
/// @param list 原始数据列表，每条 dict 含 date / temperature / humidity
/// @param summaryInfo 汇总信息字典：
///        macAddress         (NSString)  设备 MAC
///        samplingInterval   (NSString)  采样间隔(秒)
///        storageInterval    (NSString)  存储间隔(秒)
///        hasHumidity        (NSNumber/BOOL) 是否含湿度
+ (void)exportExcelWithTHDataList:(NSArray <NSDictionary *>*)list
                       summaryInfo:(NSDictionary *)summaryInfo
                         sucBlock:(void(^)(void))sucBlock
                      failedBlock:(void(^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
