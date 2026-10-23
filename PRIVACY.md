# Privacy / 隐私说明

## Runtime data

- The waveform library draws supplied numeric levels; it does not collect audio itself.
- The demo requests microphone and speech recognition access only after Start is tapped.
- Microphone buffers are sent to Apple's Speech framework. Depending on availability and system behavior, recognition may use Apple servers; offline-only processing is not enforced.
- The demo does not write recordings or transcripts to disk, add analytics, or send them to an application-owned backend. A transcript remains visible in memory during the session.
- Leaving the page stops capture and cancels the recognition task. The operating system manages its own permissions and speech service behavior.

## Repository hygiene

Do not commit signing identities, development team IDs, device identifiers, certificates, provisioning profiles, local account emails, recordings containing personal speech, or transcripts. Keep local signing changes out of commits. Review screenshots and videos before publication.

The current working tree removes the previously configured personal team ID, author contact email and tracked Xcode user settings. This is a current-version cleanup; it does not rewrite old Git history or establish that historical media is free of personal information. New documentation uses a synthetic static preview.

## 中文

波形库只绘制传入的数值，不自行采集录音。演示 App 在点击开始后申请麦克风和语音识别权限，并将音频交给 Apple Speech；识别可能通过 Apple 服务器完成，不保证离线。示例不将录音或转写写入磁盘，也没有分析埋点或自有上传后端。离开页面后停止采集并取消识别。

不要提交个人签名、团队 ID、设备标识、证书、描述文件、账号邮箱及含个人内容的录音和转写。本次清理针对当前版本，没有重写历史提交；旧媒体尚未经过完整隐私审查。新文档使用不含个人转写的合成静态预览。
