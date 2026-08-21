//
//  MKBXSTempAlertThresholdCell.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSTempAlertThresholdCellModel : NSObject

@property (nonatomic, assign)BOOL isOn;

/// 最大温度阈值 (Unit: ℃)
@property (nonatomic, copy)NSString *maxTemperature;

/// 最小温度阈值 (Unit: ℃)
@property (nonatomic, copy)NSString *minTemperature;

/// 触发计数
@property (nonatomic, copy)NSString *count;

@end

@protocol MKBXSTempAlertThresholdCellDelegate <NSObject>

- (void)bxs_tempAlertThresholdCell_thresholdStatusChanged:(BOOL)isOn;

- (void)bxs_tempAlertThresholdCell_temperatureChanged:(NSString *)maxTemperature
                                       minTemperature:(NSString *)minTemperature;

- (void)bxs_tempAlertThresholdCell_tempAlertStatusClear;

@end

@interface MKBXSTempAlertThresholdCell : MKBaseCell

@property (nonatomic, strong)MKBXSTempAlertThresholdCellModel *dataModel;

@property (nonatomic, weak)id <MKBXSTempAlertThresholdCellDelegate>delegate;

+ (MKBXSTempAlertThresholdCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
