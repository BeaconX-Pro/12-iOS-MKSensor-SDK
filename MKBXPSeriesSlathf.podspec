Pod::Spec.new do |s|
  s.name             = 'MKBXPSeriesSlathf'
  s.version          = '0.0.2'
  s.summary          = 'A short description of MKBXPSeriesSlathf.'
  s.description      = <<-DESC
TODO: Add long description of the pod here.
                       DESC
  s.homepage         = 'https://github.com/lovexiaoxia/MKBXPSeriesSlathf'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'lovexiaoxia' => 'aadyx2007@163.com' }
  s.source           = { :git => 'https://github.com/lovexiaoxia/MKBXPSeriesSlathf.git', :tag => s.version.to_s }
  s.ios.deployment_target = '14.0'
  
  # ========== 资源文件 ==========
  s.resource_bundles = {
    'MKBXPSeriesSlathf' => ['MKBXPSeriesSlathf/Assets/*.png']
  }
  
  # ========== ConnectManager 层 ==========
  s.subspec 'ConnectManager' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/ConnectManager/**/*.{h,m}'
    ss.dependency 'MKBaseModuleLibrary'
    ss.dependency 'MKBXPSeriesSlathf/SDK'
  end
  
  # ========== CTMediator 路由层 ==========
  s.subspec 'CTMediator' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/CTMediator/**/*.{h,m}'
    ss.dependency 'CTMediator'
  end
  
  # ========== SDK 层（对外提供，客户只需要这个）==========
  s.subspec 'SDK' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/SDK/**/*.{h,m}'
    ss.dependency 'MKBaseBleModule'
  end
  
  # ========== Target 层 ==========
  s.subspec 'Target' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/Target/**/*.{h,m}'
    ss.dependency 'MKBXPSeriesSlathf/Functions'
  end
  
  # ========== Expand 层 ==========
  s.subspec 'Expand' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/Expand/**/*.{h,m}'
    ss.dependency 'MKBaseModuleLibrary'
    ss.dependency 'MKCustomUIModule'
    ss.dependency 'BRPickerView'
  end
  
  # ========== Functions 层（包含所有页面，客户不需要）==========
  s.subspec 'Functions' do |ss|
    ss.source_files = 'MKBXPSeriesSlathf/Classes/Functions/**/*.{h,m}'

    ss.dependency 'MKBXPSeriesSlathf/ConnectManager'
    ss.dependency 'MKBXPSeriesSlathf/SDK'
    ss.dependency 'MKBXPSeriesSlathf/CTMediator'
    ss.dependency 'MKBXPSeriesSlathf/Expand'

    ss.dependency 'MKBaseModuleLibrary'
    ss.dependency 'MKCustomUIModule'
    ss.dependency 'MKBeaconXCustomUI'
    ss.dependency 'HHTransition'
    ss.dependency 'MLInputDodger'
    ss.dependency 'NordicDFU', '4.16.0'
    ss.dependency 'MKAtmosicDFUWapper', '0.1.13'

  end
  
end
