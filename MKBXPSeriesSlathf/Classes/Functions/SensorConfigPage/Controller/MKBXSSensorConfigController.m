//
//  MKBXSSensorConfigController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/24.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKBXSSensorConfigController.h"

#import "Masonry.h"
#import "MKBaseTableView.h"
#import "MKMacroDefines.h"
#import "UIView+MKAdd.h"

#import "MKHudManager.h"
#import "MKNormalTextCell.h"

#import "MKBXSConnectManager.h"

//#import "MKBXSSensorConfigModel.h"

#import "MKBXSAccelerationController.h"
#import "MKBXSHallSensorConfigController.h"
#import "MKBXSSensorController.h"
#import "MKBXSSensorAdvancedController.h"

@interface MKBXSSensorConfigController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *dataList;

//@property (nonatomic, strong)MKBXSSensorConfigModel *dataModel;

@end

@implementation MKBXSSensorConfigController

- (void)dealloc {
    NSLog(@"MKBXSSensorConfigController销毁");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self loadSectionDatas];
//    [self readDatasFromDevice];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    MKNormalTextCellModel *cellModel = self.dataList[indexPath.row];
    if (ValidStr(cellModel.methodName) && [self respondsToSelector:NSSelectorFromString(cellModel.methodName)]) {
        [self performSelector:NSSelectorFromString(cellModel.methodName) withObject:nil];
    }
}

#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MKNormalTextCell *cell = [MKNormalTextCell initCellWithTableView:tableView];
    cell.dataModel = self.dataList[indexPath.row];
    return cell;
}

#pragma mark - Push Methods

/// 跳转到三轴加速度计配置页面
- (void)pushAxisSensor {
    MKBXSAccelerationController *vc = [[MKBXSAccelerationController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 跳转到霍尔传感器配置页面
- (void)pushHallSensor {
    MKBXSHallSensorConfigController *vc = [[MKBXSHallSensorConfigController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 跳转到温湿度/温度传感器页面
- (void)pushSensor {
    MKBXSConnectManager *manager = [MKBXSConnectManager shared];
    
    // deviceType == SLATHF 时使用普通页面，否则使用高级页面
    BOOL isSLATHF = (manager.deviceType == MKBXSDeviceType_SLATHF);
    
    if (isSLATHF) {
        MKBXSSensorController *vc = [[MKBXSSensorController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
    } else {
        MKBXSSensorAdvancedController *vc = [[MKBXSSensorAdvancedController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

#pragma mark - Load Section Datas
- (void)loadSectionDatas {
    MKBXSConnectManager *manager = [MKBXSConnectManager shared];
    
    // 1. 三轴加速度计 - accStatus > 0 时显示
    if (manager.accStatus > 0) {
        MKNormalTextCellModel *cellModel = [[MKNormalTextCellModel alloc] init];
        cellModel.leftMsg = @"3-axis accelerometer";
        cellModel.showRightIcon = YES;
        cellModel.methodName = @"pushAxisSensor";
        [self.dataList addObject:cellModel];
    }
    
    // 2. 霍尔传感器 -
    // 对于BXP-S-E(DL001)不显示该功能
    // hallStatus 和 resetByButton 都不为 YES 时显示
    if (manager.deviceType != MKBXSDeviceType_Nordic && !manager.hallStatus && !manager.resetByButton) {
        MKNormalTextCellModel *cellModel = [[MKNormalTextCellModel alloc] init];
        cellModel.leftMsg = @"Hall sensor";
        cellModel.showRightIcon = YES;
        cellModel.methodName = @"pushHallSensor";
        [self.dataList addObject:cellModel];
    }
    
    // 3. 温湿度/温度传感器
    // thStatus: 1=SHT30/SHT31, 2=SHT40, 3=STS40(温度), 4=SHT43
    if (manager.thSensorType == MKBXSTHSensorType_temperature) {
        // 纯温度
        MKNormalTextCellModel *cellModel = [[MKNormalTextCellModel alloc] init];
        cellModel.leftMsg = @"Temperature";
        cellModel.showRightIcon = YES;
        cellModel.methodName = @"pushSensor";
        [self.dataList addObject:cellModel];
    } else if (manager.thSensorType == MKBXSTHSensorType_TH) {
        // 温湿度
        MKNormalTextCellModel *cellModel = [[MKNormalTextCellModel alloc] init];
        cellModel.leftMsg = @"Temperature & Humidity";
        cellModel.showRightIcon = YES;
        cellModel.methodName = @"pushSensor";
        [self.dataList addObject:cellModel];
    }
    // thStatus == 0 时不显示任何传感器入口
    
    [self.tableView reloadData];
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = @"Sensor configurations";
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.top.equalTo(self.view).offset(kTopBarHeight);
        make.bottom.equalTo(self.view).offset(-kSafeAreaHeight);
    }];
}

#pragma mark - Getter
- (MKBaseTableView *)tableView {
    if (!_tableView) {
        _tableView = [[MKBaseTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = COLOR_WHITE_MACROS;
        _tableView.delegate = self;
        _tableView.dataSource = self;
    }
    return _tableView;
}

- (NSMutableArray *)dataList {
    if (!_dataList) {
        _dataList = [NSMutableArray array];
    }
    return _dataList;
}

//- (MKBXSSensorConfigModel *)dataModel {
//    if (!_dataModel) {
//        _dataModel = [[MKBXSSensorConfigModel alloc] init];
//    }
//    return _dataModel;
//}

@end
