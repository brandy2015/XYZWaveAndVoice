# XYZWaveAndVoice: SwiftPM support / 支持说明
iOS/iPadOS 18+ · Swift 6 · Swift tools 6.2+. In Xcode Add Package Dependencies, select branch `main`. CocoaPods podspec is unchanged; avoid including both copies of the library in one host.

```swift
.package(url: "https://github.com/brandy2015/XYZWaveAndVoice.git", branch: "main")
.product(name: "XYZWaveAndVoice", package: "XYZWaveAndVoice")
// source:
import XYZWaveAndVoice
```

无外部 SPM 依赖。现有 4 个波形测试在 iOS 27.3 Simulator 通过；尚未验证 iOS 18 运行。

No external dependency. Four existing waveform tests passed on the iOS 27.3 simulator. The iOS 18 runtime is untested.

Verified with Xcode 27.3 (27C47), Swift 6.4.4, iOS 27.3 SDK; consumer deployment target 18.0. Native iOS 18 runtime, full Pod integration, production archive and hosted CI remain unverified.

## Distribution policy

Only SwiftPM on `main` is maintained. Prior CocoaPods releases and tags are unchanged; [pre-cutover source](https://github.com/brandy2015/XYZWaveAndVoice/tree/ca79ce17f78fb92c2236e852afa2520286a810d9). No CocoaPods release is part of this cutover.
