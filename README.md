# XYZWaveAndVoice

## 当前维护方式 / Maintained distribution

 只维护 Swift Package Manager。Xcode → Add Package Dependencies，使用 `https://github.com/brandy2015/XYZWaveAndVoice.git`，选择 **Branch: `main`**，链接 `XYZWaveAndVoice`。最低 iOS/iPadOS 18，使用 Swift 6 语言模式。现有应用应提交 `Package.resolved`，并移除同一产品及共有依赖的 CocoaPods 链接，避免重复链接。

 SwiftPM is the only maintained distribution. Add the URL above using the `main` branch and select `XYZWaveAndVoice`. Existing CocoaPods releases and tags remain available but receive no new updates. Any CocoaPods instructions below are historical only. [Historical source](https://github.com/brandy2015/XYZWaveAndVoice/tree/ca79ce17f78fb92c2236e852afa2520286a810d9) · [SwiftPM details](SPM_SUPPORT.md).

 [中文](README_CN.md) · [Privacy](PRIVACY.md) · [Changes](CHANGELOG.md)

A lightweight UIKit waveform with cyan–violet gradients, layered glow, translucent ribbons and smooth audio response. The demo combines the view with Apple's Speech framework for live transcription.

<p align="center"><img src="Arts/wave-preview.png" width="320" alt="Illustrative static preview of the voice studio interface" /></p>

*Illustrative static preview, not a device screenshot. Sample text is synthetic.*

## Features

- Configurable gradient colors, glow, wave count and line widths.
- Fast attack / gentle release smoothing and bounded rendering work.
- Responsive dark demo with start/stop controls and a live transcript.
- A single microphone input feeds recognition and waveform levels.
- Permission requests only after tapping Start; recording stops when leaving the screen.
- Reduced-motion support in the demo.

The library target exports `XYZWaveformView` only. Speech recognition is demonstrated in `XYZWaveAndVoice/VoiceInputViewController.swift`. Speaker identification and biometric authentication are not implemented.

## Requirements

- iOS 15 or later.
- Swift Package tools 5.5 or later; an Xcode version compatible with your device's iOS.

## Installation

### Swift Package Manager

Add `https://github.com/brandy2015/XYZWaveAndVoice.git` in Xcode's package dependencies. Select `main` to try the unreleased visual update.

### CocoaPods（历史资料，不再维护）
```ruby
pod 'XYZWaveAndVoice'
```

The published Pod version may predate the changes on `main`. To try the current source:

```ruby
pod 'XYZWaveAndVoice', :git => 'https://github.com/brandy2015/XYZWaveAndVoice.git', :branch => 'main'
```

## Usage

```swift
import XYZWaveAndVoice

let waveform = XYZWaveformView()
waveform.backgroundColor = .clear
waveform.waveColor = .systemCyan
waveform.secondaryColor = .systemPurple
waveform.glowIntensity = 0.65
waveform.numberOfWaves = 5

// Supply normalized microphone levels on the main thread each display frame.
waveform.updateWithLevel(0.25)
waveform.phaseShift = UIAccessibility.isReduceMotionEnabled ? 0 : -0.055
```

The view does not schedule its own animation. Drive it with a display link or your audio UI update loop. Zero/negative wave counts and invalid sampling densities skip drawing; nonfinite audio levels are treated as silence. Rendering is capped at 24 layers and 1,024 samples per layer.

## Run the demo on an iPhone

1. Open `XYZWaveAndVoice.xcodeproj`. The demo does not require CocoaPods installation.
2. Select the app target, then choose your own Team under Signing & Capabilities. Personal signing information is intentionally absent from the shared project.
3. Connect and unlock your iPhone; complete the system's trust/developer setup if prompted.
4. Select the iPhone as the run destination and press Run.
5. Tap Start listening and grant microphone and speech permissions. The sample recognizer uses `en_US`; change its locale in the controller for another language.

The included Info.plist supplies `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription`. Apps integrating the speech example must supply their own descriptions. Speech recognition may use Apple's servers; see [Privacy](PRIVACY.md).

## Validation

Unsigned device build:

```sh
xcodebuild -project XYZWaveAndVoice.xcodeproj -scheme XYZWaveAndVoice \
  -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

Open `Package.swift` in Xcode to run package tests on an installed iOS simulator. Regression tests cover valid amplitudes, invalid levels, invalid drawing settings and extreme styling values. Compilation checks do not replace a real microphone/device test.

## License

MIT. See [LICENSE](LICENSE).

## SwiftPM / SPM

从 `https://github.com/brandy2015/XYZWaveAndVoice.git` 选择 `main` 分支，链接 `XYZWaveAndVoice` 并 `import XYZWaveAndVoice`。iOS/iPadOS 18+、Swift 6。详见 [SPM_SUPPORT.md](SPM_SUPPORT.md)。
