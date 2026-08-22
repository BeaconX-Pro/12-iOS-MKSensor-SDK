//
//  MKBXSFilterHistoryHeaderView.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol MKBXSFilterHistoryHeaderViewDelegate <NSObject>

- (void)bxs_filterHistoryHeaderView_switchButtonPressed:(BOOL)selected;

- (void)bxs_filterHistoryHeaderView_exportButtonPressed;

@end

@interface MKBXSFilterHistoryHeaderView : UIView

@property (nonatomic, weak)id <MKBXSFilterHistoryHeaderViewDelegate>delegate;

- (void)updateSumRecord:(NSString *)record;

@end

NS_ASSUME_NONNULL_END
