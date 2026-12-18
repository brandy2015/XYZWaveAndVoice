# XYZWaveAndVoice

## 当前维护方式 / Maintained distribution

 只维护 Swift Package Manager。Xcode → Add Package Dependencies，使用 `https://github.com/brandy2015/XYZWaveAndVoice.git`，选择 **Branch: `main`**，链接 `XYZWaveAndVoice`。最低 iOS/iPadOS 18，使用 Swift 6 语言模式。现有应用应提交 `Package.resolved`，并移除同一产品及共有依赖的 CocoaPods 链接，避免重复链接。

 SwiftPM is the only maintained distribution. Add the URL above using the `main` branch and select `XYZWaveAndVoice`. Existing CocoaPods releases and tags remain available but receive no new updates. Any CocoaPods instructions below are historical only. [Historical source](https://github.com/brandy2015/XYZWaveAndVoice/tree/ca79ce17f78fb92c2236e852afa2520286a810d9) · [SwiftPM details](SPM_SUPPORT.md).

 [English](README.md) · [隐私说明](PRIVACY.md) · [更新记录](CHANGELOG.md)

轻量 UIKit 声音波形视图，提供青蓝—紫罗兰渐变、多层柔光、半透明波带和音量平滑过渡。演示 App 使用 Apple Speech 实现实时转写。

<p align="center"><img src="Arts/wave-preview.png" width="320" alt="语音工作室界面的静态示意预览" /></p>

*图片为静态示意预览，并非真机截图；示例文字为合成内容。*

## 功能

- 支持渐变配色、辉光强度、波形数量及线宽配置。
- 音量快速响应、柔和回落，并限制单帧绘制量。
- 深色自适应演示界面，包含开始/停止按钮和实时转写区域。
- 同一条麦克风输入同时驱动转写和波形。
- 点击开始后才申请权限，离开页面自动停止录音。
- 示例支持系统“减弱动态效果”。

库目标仅导出 `XYZWaveformView`。语音识别位于 `XYZWaveAndVoice/VoiceInputViewController.swift` 示例中，当前没有实现说话人识别和声纹身份认证。

## 要求与安装

iOS 15+、Swift Package tools 5.5+；Xcode 需要支持手机的 iOS 版本。

在 Xcode 的 Package Dependencies 添加：

```
https://github.com/brandy2015/XYZWaveAndVoice.git
```

选择 `main` 分支体验尚未发布的新视觉效果。CocoaPods：

```ruby
pod 'XYZWaveAndVoice'
```

已发布的 Pod 版本可能早于本次修改。使用当前源码：

```ruby
pod 'XYZWaveAndVoice', :git => 'https://github.com/brandy2015/XYZWaveAndVoice.git', :branch => 'main'
```

## 使用

```swift
import XYZWaveAndVoice

let waveform = XYZWaveformView()
waveform.backgroundColor = .clear
waveform.waveColor = .systemCyan
waveform.secondaryColor = .systemPurple
waveform.glowIntensity = 0.65
waveform.numberOfWaves = 5
// 主线程每帧传入归一化音量。
waveform.updateWithLevel(0.25)
waveform.phaseShift = UIAccessibility.isReduceMotionEnabled ? 0 : -0.055
```

视图自身不启动动画定时器；由显示链接或音频 UI 更新循环驱动。波形数量非正或采样间距无效时跳过绘制，非有限音量值按静音处理。最多绘制 24 层，每层最多 1,024 个采样点。

## 运行到 iPhone

1. 打开 `XYZWaveAndVoice.xcodeproj`，演示工程无需安装 CocoaPods。
2. 在 App target 的 Signing & Capabilities 中选择自己的 Team。公共工程不保存个人开发团队信息。
3. 连接并解锁 iPhone，按系统提示完成信任和开发配置。
4. 将手机选为运行目标，点击 Run。
5. 点击 Start listening，允许麦克风和语音识别权限。示例默认 `en_US`，其他语言可修改控制器中的 locale。

示例 Info.plist 已包含 `NSMicrophoneUsageDescription` 与 `NSSpeechRecognitionUsageDescription`；集成示例的其他 App 需自行配置。语音识别可能使用 Apple 服务器，详见[隐私说明](PRIVACY.md)。

## 验证

```sh
xcodebuild -project XYZWaveAndVoice.xcodeproj -scheme XYZWaveAndVoice \
  -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

在 Xcode 中打开 `Package.swift`，选择已安装的 iOS 模拟器运行测试。回归用例覆盖有效音量、无效音量、异常绘制参数和极端外观配置。编译检查不能替代真机麦克风测试。

## 许可证

MIT，见 [LICENSE](LICENSE)。
