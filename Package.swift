// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "MKBXPSeriesSlathf",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "MKBXPSeriesSlathf",
            targets: ["MKBXPSeriesSlathf"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseModuleLibrary.git", from: "2.2.15"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseBleModule.git", from: "1.1.6"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKCustomUIModule.git", from: "2.1.14"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBeaconXCustomUI.git", from: "1.0.16"),
        .package(url: "https://github.com/nordicsemi/IOS-DFU-Library.git", from: "4.16.0"),
        .package(url: "https://github.com/agiapp/BRPickerView.git", from: "3.0.0"),
    ],
    targets: [
        .target(
            name: "MKBXPSeriesSlathf",
            dependencies: [
                "MKBaseModuleLibrary",
                "MKBaseBleModule",
                "MKCustomUIModule",
                "MKBeaconXCustomUI",
                .product(name: "NordicDFU", package: "ios-dfu-library"),
                "BRPickerView",
            ],
            path: "MKBXPSeriesSlathf",
            exclude: [
                // Temporarily excluded: libxlsxwriter C source not vendored for SPM
                "Classes/Expand/ExcelManager/MKBXSExcelManager.h",
                "Classes/Expand/ExcelManager/MKBXSExcelManager.m",
                // Temporarily excluded: binaryTarget platform conflict with SwiftCBOR
                "Classes/Functions/UpdatePage/Model/MKBXSAtmosicDFUModule.h",
                "Classes/Functions/UpdatePage/Model/MKBXSAtmosicDFUModule.m",
            ],
            sources: ["Classes"],
            resources: [.process("Assets")],
            publicHeadersPath: "Classes/PublicHeaders",
            cSettings: [
                // Vendored libs
                .headerSearchPath("Classes/Vendor/CTMediator"),
                .headerSearchPath("Classes/Vendor/HHTransition"),
                .headerSearchPath("Classes/Vendor/MLInputDodger"),
                // Core dirs
                .headerSearchPath("Classes/SDK"),
                .headerSearchPath("Classes/Target"),
                .headerSearchPath("Classes/CTMediator"),
                .headerSearchPath("Classes/ConnectManager"),
                // Expand
                .headerSearchPath("Classes/Expand/ExcelManager"),
                .headerSearchPath("Classes/Expand/View/ExportDataHeaderView"),
                .headerSearchPath("Classes/Expand/View/FilterHistoryDataView"),
                .headerSearchPath("Classes/Expand/View/HistoryMaskView"),
                .headerSearchPath("Classes/Expand/View/SyncTimeCell"),
                .headerSearchPath("Classes/Expand/View/TempAlertThresholdCell"),
                .headerSearchPath("Classes/Expand/View/THCurveView"),
                // Functions - AboutPage
                .headerSearchPath("Classes/Functions/AboutPage/Controller"),
                // Functions - AccelerationPage
                .headerSearchPath("Classes/Functions/AccelerationPage/Controller"),
                .headerSearchPath("Classes/Functions/AccelerationPage/Model"),
                .headerSearchPath("Classes/Functions/AccelerationPage/View"),
                // Functions - DeviceInfoPage
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Controller"),
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Model"),
                // Functions - ExportData
                .headerSearchPath("Classes/Functions/ExportData/Controller"),
                .headerSearchPath("Classes/Functions/ExportData/View"),
                // Functions - ExportMarkDataPage
                .headerSearchPath("Classes/Functions/ExportMarkDataPage/Controller"),
                .headerSearchPath("Classes/Functions/ExportMarkDataPage/View"),
                // Functions - FilterHistoryDataPage
                .headerSearchPath("Classes/Functions/FilterHistoryDataPage /Controller"),
                .headerSearchPath("Classes/Functions/FilterHistoryDataPage /View"),
                // Functions - HallSensorPage
                .headerSearchPath("Classes/Functions/HallSensorPage/Controller"),
                .headerSearchPath("Classes/Functions/HallSensorPage/Model"),
                .headerSearchPath("Classes/Functions/HallSensorPage/View"),
                // Functions - QuickSwitchPage
                .headerSearchPath("Classes/Functions/QuickSwitchPage/Controller"),
                .headerSearchPath("Classes/Functions/QuickSwitchPage/Model"),
                // Functions - RemoteReminderPage
                .headerSearchPath("Classes/Functions/RemoteReminderPage/Controller"),
                .headerSearchPath("Classes/Functions/RemoteReminderPage/Model"),
                .headerSearchPath("Classes/Functions/RemoteReminderPage/View"),
                // Functions - ScanPage
                .headerSearchPath("Classes/Functions/ScanPage/Adopter"),
                .headerSearchPath("Classes/Functions/ScanPage/Controller"),
                .headerSearchPath("Classes/Functions/ScanPage/Model"),
                .headerSearchPath("Classes/Functions/ScanPage/View"),
                // Functions - SensorConfigPage
                .headerSearchPath("Classes/Functions/SensorConfigPage/Controller"),
                .headerSearchPath("Classes/Functions/SensorConfigPage/Model"),
                // Functions - SensorPage
                .headerSearchPath("Classes/Functions/SensorPage/Controller"),
                .headerSearchPath("Classes/Functions/SensorPage/Model"),
                .headerSearchPath("Classes/Functions/SensorPage/View"),
                // Functions - SettingPage
                .headerSearchPath("Classes/Functions/SettingPage/Controller"),
                .headerSearchPath("Classes/Functions/SettingPage/Model"),
                // Functions - SlotPage
                .headerSearchPath("Classes/Functions/SlotPage/Controller"),
                .headerSearchPath("Classes/Functions/SlotPage/Model"),
                // Functions - TabBarPage
                .headerSearchPath("Classes/Functions/TabBarPage/Controller"),
                // Functions - TriggerPages
                .headerSearchPath("Classes/Functions/TriggerPages/Controller"),
                .headerSearchPath("Classes/Functions/TriggerPages/Defines"),
                .headerSearchPath("Classes/Functions/TriggerPages/Manager"),
                .headerSearchPath("Classes/Functions/TriggerPages/Model"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotBeaconCell"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotFramePickView"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotParamCell"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotSersorInfoCell"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotUIDCell"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/SlotURLCell"),
                .headerSearchPath("Classes/Functions/TriggerPages/View/TriggerSlotParamCell"),
                // Functions - UpdatePage
                .headerSearchPath("Classes/Functions/UpdatePage/Controller"),
                .headerSearchPath("Classes/Functions/UpdatePage/Model"),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth"),
                .linkedFramework("MessageUI"),
                .linkedFramework("UniformTypeIdentifiers"),
            ]
        )
    ]
)
