//
//  MKBXSFilterHistoryDataView.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/2/22.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol MKBXSFilterHistoryDataViewDelegate <NSObject>

- (void)bxs_dateSelectedView_startPressed:(NSString *)startDate endDate:(NSString *)endDate;

@end

@interface MKBXSFilterHistoryDataView : UIView

@property (nonatomic, weak)id <MKBXSFilterHistoryDataViewDelegate>delegate;

/// 底部两个统计 Label 更新
/// @param sumRecords 总记录数
/// @param filterRecords 当前已接收/已解析的记录数
- (void)updateSumRecords:(NSInteger)sumRecords
           filterRecords:(NSInteger)filterRecords;

@end

NS_ASSUME_NONNULL_END
