//
//  MKBXSSensorHeaderView.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSSensorHeaderViewModel : NSObject

@property (nonatomic, copy)NSString *temperature;

@property (nonatomic, copy)NSString *humidity;

@property (nonatomic, copy)NSString *interval;

@end

@protocol MKBXSSensorHeaderViewDelegate <NSObject>

- (void)bxs_sensorHeaderView_samplingIntervalChanged:(NSString *)interval;

@end

@interface MKBXSSensorHeaderView : UIView

@property (nonatomic, strong)MKBXSSensorHeaderViewModel *dataModel;

@property (nonatomic, weak)id <MKBXSSensorHeaderViewDelegate>delegate;

@property (nonatomic, assign)BOOL hasHumidity;

@end

NS_ASSUME_NONNULL_END
