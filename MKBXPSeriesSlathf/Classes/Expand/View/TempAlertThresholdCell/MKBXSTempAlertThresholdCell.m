//
//  MKBXSTempAlertThresholdCell.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSTempAlertThresholdCell.h"

#import "Masonry.h"

#import "MKMacroDefines.h"
#import "NSString+MKAdd.h"
#import "UIView+MKAdd.h"

#import "MKCustomUIAdopter.h"

#import "BRTextPickerView.h"

@implementation MKBXSTempAlertThresholdCellModel
@end

@interface MKBXSTempAlertThresholdCell ()

@property (nonatomic, strong)UIView *backView;

@property (nonatomic, strong)UILabel *thresholdLabel;

@property (nonatomic, strong)UIButton *thresholdBtn;

@property (nonatomic, strong)UILabel *temperatureLabel;

@property (nonatomic, strong)UILabel *statusMsgLabel;

@property (nonatomic, strong)UILabel *statusLabel;

@property (nonatomic, strong)UIButton *clearBtn;

@end

@implementation MKBXSTempAlertThresholdCell

+ (MKBXSTempAlertThresholdCell *)initCellWithTableView:(UITableView *)tableView{
    MKBXSTempAlertThresholdCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MKBXSTempAlertThresholdCellIdenty"];
    if (!cell) {
        cell = [[MKBXSTempAlertThresholdCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"MKBXSTempAlertThresholdCellIdenty"];
    }
    return cell;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.backView];
        [self.backView addSubview:self.thresholdLabel];
        [self.backView addSubview:self.thresholdBtn];
        [self.backView addSubview:self.temperatureLabel];
        [self.backView addSubview:self.statusMsgLabel];
        [self.backView addSubview:self.statusLabel];
        [self.backView addSubview:self.clearBtn];
    }
    return self;
}

#pragma mark - 父类方法
- (void)layoutSubviews{
    [super layoutSubviews];
    [self.backView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.contentView);
    }];
    [self.thresholdLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15.f);
        make.right.mas_equalTo(self.thresholdBtn.mas_left).mas_offset(-15.f);
        make.centerY.mas_equalTo(self.thresholdBtn.mas_centerY);
        make.height.mas_equalTo(MKFont(15.f).lineHeight);
    }];
    [self.thresholdBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-15.f);
        make.top.mas_equalTo(10.f);
        make.width.mas_equalTo(40.f);
        make.height.mas_equalTo(30.f);
    }];
    [self.temperatureLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.thresholdLabel.mas_left).mas_offset(10.f);
        make.right.mas_equalTo(self.thresholdLabel.mas_right).mas_offset(-10.f);
        make.top.mas_equalTo(self.thresholdBtn.mas_bottom).mas_offset(10.f);
        make.height.mas_equalTo(MKFont(13.f).lineHeight);
    }];
    [self.statusMsgLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15.f);
        make.right.mas_equalTo(self.statusLabel.mas_left).mas_offset(-10.f);
        make.centerY.mas_equalTo(self.clearBtn.mas_centerY);
        make.height.mas_equalTo(MKFont(15.f).lineHeight);
    }];
    [self.clearBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-15.f);
        make.width.mas_equalTo(40.f);
        make.top.mas_equalTo(self.temperatureLabel.mas_bottom).mas_offset(10.f);
        make.height.mas_equalTo(30.f);
    }];
    [self.statusLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self.clearBtn.mas_left).mas_offset(-10.f);
        make.width.mas_equalTo(70.f);
        make.centerY.mas_equalTo(self.clearBtn.mas_centerY);
        make.height.mas_equalTo(MKFont(13.f).lineHeight);
    }];
}

#pragma mark - event method
- (void)thresholdBtnPressed {
    self.thresholdBtn.selected = !self.thresholdBtn.selected;
    NSString *iconName = (self.thresholdBtn.selected ? @"bxs_switchSelectedIcon.png" : @"bxs_switchUnselectedIcon.png");
    [self.thresholdBtn setImage:LOADICON(@"MKBXPSeriesSlathf", @"MKBXSTempAlertThresholdCell", iconName) forState:UIControlStateNormal];
    if ([self.delegate respondsToSelector:@selector(bxs_tempAlertThresholdCell_thresholdStatusChanged:)]) {
        [self.delegate bxs_tempAlertThresholdCell_thresholdStatusChanged:self.thresholdBtn.selected];
    }
}

- (void)temperatureLabelPressed {
    [self showTemperaturePicker];
}

- (void)clearBtnPressed {
    if ([self.delegate respondsToSelector:@selector(bxs_tempAlertThresholdCell_tempAlertStatusClear)]) {
        [self.delegate bxs_tempAlertThresholdCell_tempAlertStatusClear];
    }
}

#pragma mark - Picker
- (void)showTemperaturePicker {
    // 解析当前值
    NSInteger minInteger = 0;
    NSInteger minDecimal = 0;
    NSInteger maxInteger = 0;
    NSInteger maxDecimal = 0;
    
    if (ValidStr(self.dataModel.minTemperature)) {
        float minTemp = [self.dataModel.minTemperature floatValue];
        minInteger = (NSInteger)minTemp;
        minDecimal = (NSInteger)(fabs(minTemp - minInteger) * 10 + 0.5);
        if (minDecimal == 10) {
            minDecimal = 0;
            minInteger += (minInteger >= 0 ? 1 : -1);
        }
    }
    
    if (ValidStr(self.dataModel.maxTemperature)) {
        float maxTemp = [self.dataModel.maxTemperature floatValue];
        maxInteger = (NSInteger)maxTemp;
        maxDecimal = (NSInteger)(fabs(maxTemp - maxInteger) * 10 + 0.5);
        if (maxDecimal == 10) {
            maxDecimal = 0;
            maxInteger += (maxInteger >= 0 ? 1 : -1);
        }
    }
    
    // 生成数据源: -40 ~ 85
    NSMutableArray<NSString *> *integerValues = [NSMutableArray array];
    for (NSInteger i = -40; i <= 85; i++) {
        [integerValues addObject:[NSString stringWithFormat:@"%ld", (long)i]];
    }
    
    NSMutableArray<NSString *> *decimalValues = [NSMutableArray array];
    for (NSInteger i = 0; i <= 9; i++) {
        [decimalValues addObject:[NSString stringWithFormat:@"%ld", (long)i]];
    }
    
    // 当前选中索引
    NSInteger minIntegerIndex = [integerValues indexOfObject:[NSString stringWithFormat:@"%ld", (long)minInteger]];
    if (minIntegerIndex == NSNotFound) minIntegerIndex = 40;
    NSInteger minDecimalIndex = minDecimal;
    NSInteger maxIntegerIndex = [integerValues indexOfObject:[NSString stringWithFormat:@"%ld", (long)maxInteger]];
    if (maxIntegerIndex == NSNotFound) maxIntegerIndex = 40;
    NSInteger maxDecimalIndex = maxDecimal;
    
    // 数据源: 4列
    NSArray *dataSourceArr = @[integerValues, decimalValues, integerValues, decimalValues];
    NSArray *selectIndexs = @[@(minIntegerIndex), @(minDecimalIndex), @(maxIntegerIndex), @(maxDecimalIndex)];
    
    // 使用 initWithPickerMode 自定义
    BRTextPickerView *pickerView = [[BRTextPickerView alloc] initWithPickerMode:BRTextPickerComponentMulti];
    pickerView.title = @"Temperature Threshold";
    pickerView.dataSourceArr = dataSourceArr;
    pickerView.selectIndexs = selectIndexs;
    
    // 自定义列间距和列宽
    pickerView.pickerStyle.columnSpacing = 20;
    pickerView.pickerStyle.columnWidth = 60;
    
    // 自定义头部视图：显示 Low temp threshold 和 High temp threshold
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width, 40)];
    headerView.backgroundColor = [UIColor whiteColor];
    
    UIView *lineView = [[UIView alloc] initWithFrame:CGRectMake(0, 39, [UIScreen mainScreen].bounds.size.width, 1)];
    lineView.backgroundColor = [UIColor colorWithRed:0.9 green:0.9 blue:0.9 alpha:1.0];
    [headerView addSubview:lineView];
    
    UILabel *lowLabel = [[UILabel alloc] init];
    lowLabel.text = @"Low temp threshold";
    lowLabel.textColor = [UIColor darkGrayColor];
    lowLabel.font = [UIFont systemFontOfSize:14];
    lowLabel.textAlignment = NSTextAlignmentCenter;
    lowLabel.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width / 2, 39);
    [headerView addSubview:lowLabel];
    
    UILabel *highLabel = [[UILabel alloc] init];
    highLabel.text = @"High temp threshold";
    highLabel.textColor = [UIColor darkGrayColor];
    highLabel.font = [UIFont systemFontOfSize:14];
    highLabel.textAlignment = NSTextAlignmentCenter;
    highLabel.frame = CGRectMake([UIScreen mainScreen].bounds.size.width / 2, 0, [UIScreen mainScreen].bounds.size.width / 2, 39);
    [headerView addSubview:highLabel];
    
    pickerView.pickerHeaderView = headerView;
    
    @weakify(self);
    pickerView.multiResultBlock = ^(NSArray<BRTextModel *> * _Nullable models, NSArray<NSNumber *> * _Nullable indexs) {
        @strongify(self);
        if (models.count >= 4) {
            NSString *minIntegerStr = models[0].text;
            NSString *minDecimalStr = models[1].text;
            NSString *maxIntegerStr = models[2].text;
            NSString *maxDecimalStr = models[3].text;
            
            // 🔥 修复：负数时小数部分取负
            float minIntegerValue = [minIntegerStr floatValue];
            float minDecimalValue = [minDecimalStr floatValue] / 10.0;
            if (minIntegerValue < 0) {
                minDecimalValue = -minDecimalValue;
            }
            float minTemp = minIntegerValue + minDecimalValue;
            
            float maxIntegerValue = [maxIntegerStr floatValue];
            float maxDecimalValue = [maxDecimalStr floatValue] / 10.0;
            if (maxIntegerValue < 0) {
                maxDecimalValue = -maxDecimalValue;
            }
            float maxTemp = maxIntegerValue + maxDecimalValue;
            
            // 确保 minTemp <= maxTemp
            if (minTemp > maxTemp) {
                float temp = minTemp;
                minTemp = maxTemp;
                maxTemp = temp;
            }
            
            NSString *minTempStr = [NSString stringWithFormat:@"%.1f", minTemp];
            NSString *maxTempStr = [NSString stringWithFormat:@"%.1f", maxTemp];
            
            self.temperatureLabel.text = [NSString stringWithFormat:@"%@℃ ~ %@℃", minTempStr, maxTempStr];
            self.dataModel.minTemperature = minTempStr;
            self.dataModel.maxTemperature = maxTempStr;
            
            if ([self.delegate respondsToSelector:@selector(bxs_tempAlertThresholdCell_temperatureChanged:minTemperature:)]) {
                [self.delegate bxs_tempAlertThresholdCell_temperatureChanged:maxTempStr minTemperature:minTempStr];
            }
        }
    };
    
    [pickerView show];
}

#pragma mark - setter
- (void)setDataModel:(MKBXSTempAlertThresholdCellModel *)dataModel {
    _dataModel = dataModel;
    if (!_dataModel) {
        return;
    }
    self.thresholdBtn.selected = dataModel.isOn;
    NSString *iconName = (self.thresholdBtn.selected ? @"bxs_switchSelectedIcon.png" : @"bxs_switchUnselectedIcon.png");
    [self.thresholdBtn setImage:LOADICON(@"MKBXPSeriesSlathf", @"MKBXSTempAlertThresholdCell", iconName) forState:UIControlStateNormal];
    
    NSString *minTemp = ValidStr(dataModel.minTemperature) ? dataModel.minTemperature : @"0.0";
    NSString *maxTemp = ValidStr(dataModel.maxTemperature) ? dataModel.maxTemperature : @"0.0";
    self.temperatureLabel.text = [NSString stringWithFormat:@"%@℃ ~ %@℃", minTemp, maxTemp];
    
    // 触发计数显示
    if (ValidStr(dataModel.count) && [dataModel.count integerValue] > 0) {
        self.statusLabel.text = @"Alert";
        self.statusLabel.textColor = [UIColor redColor];
    } else {
        self.statusLabel.text = @"Normal";
        self.statusLabel.textColor = [UIColor greenColor];
    }
}

#pragma mark - getter
- (UIView *)backView {
    if (!_backView) {
        _backView = [[UIView alloc] init];
        _backView.backgroundColor = COLOR_WHITE_MACROS;
    }
    return _backView;
}

- (UILabel *)thresholdLabel {
    if (!_thresholdLabel) {
        _thresholdLabel = [MKCustomUIAdopter customTextLabel];
        _thresholdLabel.text = @"Temp alert threshold";
        _thresholdLabel.font = MKFont(15.f);
        _thresholdLabel.textColor = DEFAULT_TEXT_COLOR;
    }
    return _thresholdLabel;
}

- (UIButton *)thresholdBtn {
    if (!_thresholdBtn) {
        _thresholdBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_thresholdBtn setImage:LOADICON(@"MKBXPSeriesSlathf", @"MKBXSTempAlertThresholdCell", @"bxs_switchUnselectedIcon.png") forState:UIControlStateNormal];
        [_thresholdBtn addTarget:self
                          action:@selector(thresholdBtnPressed)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _thresholdBtn;
}

- (UILabel *)temperatureLabel {
    if (!_temperatureLabel) {
        _temperatureLabel = [[UILabel alloc] init];
        _temperatureLabel.textAlignment = NSTextAlignmentLeft;
        _temperatureLabel.textColor = DEFAULT_TEXT_COLOR;
        _temperatureLabel.font = MKFont(13.f);
        _temperatureLabel.text = @"0.0℃ ~ 0.0℃";
        [_temperatureLabel addTapAction:self selector:@selector(temperatureLabelPressed)];
    }
    return _temperatureLabel;
}

- (UILabel *)statusMsgLabel {
    if (!_statusMsgLabel) {
        _statusMsgLabel = [MKCustomUIAdopter customTextLabel];
        _statusMsgLabel.text = @"Temp alert status";
        _statusMsgLabel.font = MKFont(15.f);
        _statusMsgLabel.textColor = DEFAULT_TEXT_COLOR;
    }
    return _statusMsgLabel;
}

- (UILabel *)statusLabel {
    if (!_statusLabel) {
        _statusLabel = [[UILabel alloc] init];
        _statusLabel.textColor = [UIColor greenColor];
        _statusLabel.textAlignment = NSTextAlignmentLeft;
        _statusLabel.font = MKFont(13.f);
        _statusLabel.text = @"Normal";
    }
    return _statusLabel;
}

- (UIButton *)clearBtn {
    if (!_clearBtn) {
        _clearBtn = [MKCustomUIAdopter customButtonWithTitle:@"Clear"
                                                      target:self
                                                      action:@selector(clearBtnPressed)];
    }
    return _clearBtn;
}

@end
