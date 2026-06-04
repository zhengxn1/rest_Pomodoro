# BackBreaker 项目上下文

## 项目约束
- 技术栈：Swift + SwiftUI + 少量 AppKit，目标平台 macOS 12+。
- 第一版只实现 P0 功能，不引入后端、数据库或第三方库。
- 当前仓库已生成 P0 源码文件和最小 `BackBreaker.xcodeproj` 工程文件。

## 变更日志
- 2026-06-04：按 `.ai/specs/p0-desktop-pomodoro-v1.md` 实现 P0 源码：主窗口倒计时、设置持久化、提醒全屏窗口、防误关、提醒倒计时关闭、跳过休息二次确认、系统提示音和关闭主窗口后继续运行。补充最小 Xcode 工程，方便新手直接打开运行。验证命令：`swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift`、`swiftc -target arm64-apple-macos12.0 BackBreaker/*.swift -o /tmp/BackBreakerCheck`、`xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build`。
- 2026-06-04：修复 BUG-1 和 BUG-2：主窗口设置区改为标题和分段选择器上下布局，专注时长改为按秒保存和计算，新增 `30秒` 测试选项，并兼容旧 `focusMinutes` 设置。验证命令：`swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift`、`xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build`。
- 2026-06-04：按 `.ai/specs/reminder-scrolling-captions.md` 增强提醒弹窗视觉：新增低透明度三轨滚动字幕背景层，主文案、副文案和倒计时保持稳定前景层，字幕层禁用点击响应。验证命令：`swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift`、`xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build`。
- 2026-06-04：按 `.ai/specs/reminder-playful-bubbles.md` 升级提醒弹窗为活泼风格：新增柔和渐变背景、彩色渐变主标题、漂浮气泡字幕和彩色滚动字幕，保留主内容层级和跳过按钮可点击性。验证命令：`swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift`、`xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build`。
- 2026-06-04：按 `.ai/specs/reminder-30s-instrumental-music.md` 增加提醒弹窗 30 秒纯音乐：新增 `ReminderMusicPlayer`，用 AVFoundation 程序生成轻快纯音乐，复用「提示音」开关，并在提醒结束、跳过或重置时停止播放。验证命令：`swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift`、`xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build`。
