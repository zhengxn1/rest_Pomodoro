# 提醒弹窗轻快音乐技术规格书

## 目标
- 在提醒弹窗出现时播放一段轻快、开心、不吓人的短音乐。
- 音乐风格要匹配当前活泼气泡提醒页，不再只是系统 `Glass` 一声提示音。
- 不使用流行歌曲、网络音乐或有版权风险的音频。
- 不引入第三方库，不增加复杂资源管理。
- 保留现有「提示音」开关：关闭时不播放音乐。

## 当前问题定位

当前提醒音乐逻辑在 `BackBreaker/TimerViewModel.swift`：

```swift
if settings.soundEnabled {
    NSSound(named: NSSound.Name("Glass"))?.play()
}
```

现状：
- 只是播放 macOS 系统音效 `Glass` 一声。
- 声音偏“提示”，不是“音乐”。
- 和现在的彩色气泡、活泼文案风格不完全匹配。

当前设置逻辑：
- `SettingsStore.swift` 已有 `soundEnabled`。
- `MainView.swift` 已有「提示音」开关。
- 因此这次不需要新增设置项，继续复用现有开关。

## 音乐选择判断

我建议不要加入真实歌曲，也不要下载外部音频，原因：

- 容易有版权风险。
- 需要额外资源文件和打包配置。
- 第一版项目结构会变复杂。
- 用户被强制打断时，不适合播放太长或太强烈的音乐。

推荐方案：用 `AVFoundation` 程序化播放一段 3-4 秒的“轻快上行小旋律”。

音乐风格：
- 像“叮咚、叮咚、起来啦”的短旋律。
- 音高向上，情绪明亮。
- 节奏轻快但不刺耳。
- 音量较低，避免突然吓到用户。

建议音符：

```text
C5  E5  G5  C6  G5  E5  A5  C6
```

节奏：

```text
每个音 0.22-0.30 秒，总时长约 2.5-3 秒
```

音色：
- 使用系统 `NSSound` 无法定制旋律。
- 使用 `AVAudioEngine + AVAudioSourceNode` 可以生成简单正弦波/柔和波形。
- 第一版不追求复杂乐器音色，只要轻快、干净、稳定即可。

## 一次性解决方案

新增一个小型音乐播放器类：

```swift
final class ReminderMelodyPlayer
```

职责：
- 当提醒开始时播放短旋律。
- 当提醒结束、重置或跳过时停止播放。
- 不持久循环播放，避免烦躁。
- 由现有 `soundEnabled` 控制。

### 为什么不循环

提醒窗口本身已经很强制，音乐如果循环会容易烦躁。第一版建议：

- 提醒弹出时播放一次 3 秒左右短旋律。
- 用户注意到提醒即可。
- 后续视觉弹窗继续承担打断功能。

如果后续需要，可以 P1 再加“循环播放 / 只播放一次”设置。

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreaker/TimerViewModel.swift` | 提醒开始时播放旋律，提醒结束/跳过/重置时停止 |
| `BackBreaker/ReminderMelodyPlayer.swift` | 新增轻快短旋律播放器 |
| `BackBreaker.xcodeproj/project.pbxproj` | 将新 Swift 文件加入 Xcode 工程 |
| `.ai/project.md` | 记录本次音乐增强和验证命令 |

## 契约设计

### 数据

不新增 UserDefaults 字段。

继续使用现有字段：

```swift
settings.soundEnabled: Bool
```

兼容策略：
- 已关闭提示音的用户不会听到音乐。
- 已开启提示音的用户从系统 `Glass` 升级为轻快短旋律。

### 接口

新增内部类：

```swift
final class ReminderMelodyPlayer {
    func play()
    func stop()
}
```

`play()`：
- 如果正在播放，先停止再重新开始。
- 播放内置短旋律。
- 播放完成后自动停止。

`stop()`：
- 立即停止音频引擎和计时器。
- 可重复调用，不崩溃。

### 音频实现

建议使用：

```swift
import AVFoundation
```

实现方式：
- `AVAudioEngine`
- `AVAudioSourceNode`
- 根据当前播放时间计算当前音符频率。
- 使用简单正弦波并加轻微音量包络，避免爆音。

旋律数据：

```swift
private let notes: [(frequency: Double, duration: Double)] = [
    (523.25, 0.24), // C5
    (659.25, 0.24), // E5
    (783.99, 0.28), // G5
    (1046.50, 0.34), // C6
    (783.99, 0.24), // G5
    (659.25, 0.24), // E5
    (880.00, 0.30), // A5
    (1046.50, 0.42) // C6
]
```

音量：
- 默认 0.12-0.18。
- 避免强制弹窗出现时声音太突兀。

### 界面

主窗口界面不变：
- 继续显示「提示音」开关。
- 不新增音乐设置。

提醒弹窗界面不变：
- 音乐只在提醒开始时播放。
- 不增加播放控件，保持简单。

## 实施步骤

1. 新增 `BackBreaker/ReminderMelodyPlayer.swift`。
2. 在 `ReminderMelodyPlayer.swift` 中实现 `play()` 和 `stop()`。
3. 在 `TimerViewModel.swift` 新增：
   ```swift
   private let melodyPlayer = ReminderMelodyPlayer()
   ```
4. 在 `startReminder()` 中：
   - 如果 `settings.soundEnabled == true`，调用 `melodyPlayer.play()`。
   - 移除或替换原来的 `NSSound(named: "Glass")?.play()`。
5. 在 `reset()`、`finishReminder()` 中调用 `melodyPlayer.stop()`。
6. 在 `skipReminder()` 触发的重置路径中确保音乐也会停止。
7. 将 `ReminderMelodyPlayer.swift` 加入 `BackBreaker.xcodeproj/project.pbxproj`。
8. 在 `.ai/project.md` 追加本次变更日志。

## 验证方式

### 命令验证

```bash
swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift
xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build
```

### 人工验证

1. 打开 App，确认「提示音」开关开启。
2. 选择 `30秒` 专注时长，点击开始。
3. 等提醒弹窗出现。
4. 确认弹窗出现时播放一段轻快短音乐。
5. 确认音乐不会一直循环，几秒后自动结束。
6. 点击「跳过休息」，确认音乐立即停止。
7. 等提醒倒计时自然结束，确认音乐不会残留。
8. 关闭「提示音」开关，再次触发提醒，确认没有音乐。

## 回滚方案

- 如果 `AVAudioEngine` 实现有兼容问题，回滚到 `NSSound(named: "Glass")?.play()`。
- 如果音乐太吵，降低 `amplitude`。
- 如果音乐太短或不明显，适当增加每个音符时长，但总时长不要超过 5 秒。
- 如果新增文件导致工程配置问题，移除 `ReminderMelodyPlayer.swift` 的工程引用，并恢复 `TimerViewModel.swift` 中原有系统音效调用。

## 目标编辑文件清单
- `BackBreaker/ReminderMelodyPlayer.swift`
- `BackBreaker/TimerViewModel.swift`
- `BackBreaker.xcodeproj/project.pbxproj`
- `.ai/project.md`
