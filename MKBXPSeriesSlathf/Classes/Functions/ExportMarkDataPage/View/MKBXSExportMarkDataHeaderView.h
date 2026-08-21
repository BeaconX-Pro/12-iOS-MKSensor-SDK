//
//  MKBXSExportMarkDataHeaderView.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol MKBXSExportMarkDataHeaderViewDelegate <NSObject>

- (void)bxs_markSyncButtonPressed;

- (void)bxs_markDeleteButtonPressed;

- (void)bxs_markExportButtonPressed;

@end

@interface MKBXSExportMarkDataHeaderView : UIView

@property (nonatomic, weak)id <MKBXSExportMarkDataHeaderViewDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
