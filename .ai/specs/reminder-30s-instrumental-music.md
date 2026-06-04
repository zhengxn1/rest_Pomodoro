# 提醒弹窗 30 秒纯音乐技术规格书

## 目标
- 在提醒弹窗出现时播放一段约 30 秒的轻快纯音乐。
- 音乐要匹配当前活泼气泡提醒页：开心、轻松、温柔，不吓人。
- 不使用流行歌曲、网络下载音乐或有版权风险的音频。
- 保留现有「提示音」开关：关闭时不播放音乐。
- 提醒结束、跳过休息、重置时音乐必须立即停止。

## 需求变化说明

上一份规格 `.ai/specs/reminder-playful-melody.md` 建议 3 秒短旋律，定位是“提醒音”。

这次用户明确要求：
- 3 秒太短。
- 可以增加到 30 秒。
- 可以使用纯音乐。

因此本次方案从“短提示旋律”升级为“30 秒纯音乐背景提醒”。

## 当前问题定位

当前提醒声音逻辑在 `BackBreaker/TimerViewModel.swift`：

```swift
if settings.soundEnabled {
    NSSound(named: NSSound.Name("Glass"))?.play()
}
```

问题：
- `Glass` 只是一声系统音效，不是音乐。
- 声音结束太快，不符合 30 秒纯音乐需求。
- 系统音效无法表达当前提醒页的活泼风格。

当前已有基础：
- `SettingsStore.swift` 已有 `soundEnabled`。
- `MainView.swift` 已有「提示音」开关。
- `TimerViewModel.swift` 已有提醒开始、结束、重置、跳过路径。

所以这次不需要新增 UI 设置，只需要替换提醒时的播放逻辑。

## 音乐选择判断

### 不建议使用外部歌曲

不使用外部歌曲或下载音频：
- 避免版权风险。
- 避免新增音频文件、资源引用和打包复杂度。
- 避免用户设备上文件缺失导致播放失败。
- 第一版项目应该保持简单。

### 推荐：程序生成 30 秒纯音乐

使用 `AVFoundation` 程序生成一段轻快纯音乐。

风格判断：
- 类似轻快八音盒 / 柔和电子琴。
- 主旋律明亮，上行感明显。
- 节奏轻，但不刺耳。
- 音量低，不打扰周围人。
- 总时长约 30 秒，不循环。

音乐结构建议：

```text
0-8 秒：轻快上行主题
8-16 秒：主题重复，稍微变化
16-24 秒：柔和下行，提醒休息
24-30 秒：短收尾，渐弱结束
```

音符设计：

```text
C5 E5 G5 C6 | A5 G5 E5 D5
F5 A5 C6 A5 | G5 E5 D5 C5
E5 G5 A5 G5 | F5 E5 D5 C5
G5 A5 C6 G5 | E5 D5 C5
```

通过重复和轻微变化扩展到 30 秒。

## 一次性解决方案

新增音乐播放器：

```swift
final class ReminderMusicPlayer
```

职责：
- 播放 30 秒轻快纯音乐。
- 支持 `play()` 和 `stop()`。
- 播放完成自动停止。
- 被 `TimerViewModel` 持有，避免播放中途对象释放。

### 为什么新建 `ReminderMusicPlayer`，不用 `NSSound`

`NSSound` 适合播放已有音频文件或系统提示音，但这次不想加入外部文件。

`AVAudioEngine + AVAudioSourceNode` 可以：
- 程序生成旋律。
- 不需要音频资源文件。
- 控制时长、音量、渐入渐出。
- 不产生版权风险。

### 音色方案

使用简单但柔和的合成音：
- 主音：正弦波。
- 辅音：很轻的高八度正弦波，让声音更像八音盒。
- 音量包络：每个音符开始和结束做短淡入淡出，避免爆音。

建议参数：

```text
总时长：30 秒
音量：0.10 - 0.14
每个音：0.32 - 0.45 秒
每句之间：轻微停顿
淡入淡出：0.02 - 0.06 秒
```

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreaker/ReminderMusicPlayer.swift` | 新增 30 秒纯音乐播放器 |
| `BackBreaker/TimerViewModel.swift` | 提醒开始播放音乐，提醒结束/跳过/重置停止音乐 |
| `BackBreaker.xcodeproj/project.pbxproj` | 将新 Swift 文件加入 Xcode 工程 |
| `.ai/project.md` | 记录本次音乐增强和验证命令 |

## 契约设计

### 数据

不新增设置字段。

继续复用：

```swift
settings.soundEnabled: Bool
```

兼容策略：
- 开关关闭：不播放任何音乐。
- 开关开启：提醒弹窗出现时播放 30 秒纯音乐。

### 接口

新增：

```swift
final class ReminderMusicPlayer {
    func play()
    func stop()
}
```

`play()`：
- 如果已经在播放，先停止。
- 启动音频引擎。
- 从头播放 30 秒纯音乐。
- 播放完成自动调用停止逻辑。

`stop()`：
- 立即停止音频引擎。
- 清理状态。
- 可重复调用，不报错、不崩溃。

### TimerViewModel 集成

新增属性：

```swift
private let musicPlayer = ReminderMusicPlayer()
```

修改 `startReminder()`：

```swift
if settings.soundEnabled {
    musicPlayer.play()
}
```

替换原来的：

```swift
NSSound(named: NSSound.Name("Glass"))?.play()
```

修改 `reset()`：

```swift
musicPlayer.stop()
```

修改 `finishReminder()`：

```swift
musicPlayer.stop()
```

`skipReminder()` 当前调用 `reset()`，因此会自动停止音乐。

### 音乐停止规则

| 场景 | 行为 |
|---|---|
| 提醒出现 | 如果提示音开启，播放 30 秒音乐 |
| 音乐自然播放完 | 自动停止 |
| 提醒倒计时结束 | 停止音乐 |
| 点击跳过休息并确认 | 停止音乐 |
| 点击重置 | 停止音乐 |
| 提示音关闭 | 不播放音乐 |

## 实施步骤

1. 新增 `BackBreaker/ReminderMusicPlayer.swift`。
2. 在 `ReminderMusicPlayer.swift` 中使用 `AVFoundation` 实现 30 秒程序化纯音乐。
3. 在 `TimerViewModel.swift` 中新增 `private let musicPlayer = ReminderMusicPlayer()`。
4. 在 `TimerViewModel.swift` 中用 `musicPlayer.play()` 替换 `NSSound(named: "Glass")?.play()`。
5. 在 `reset()` 和 `finishReminder()` 中调用 `musicPlayer.stop()`。
6. 将 `ReminderMusicPlayer.swift` 加入 `BackBreaker.xcodeproj/project.pbxproj`。
7. 在 `.ai/project.md` 追加变更日志。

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
4. 确认播放一段轻快纯音乐，而不是一声系统提示音。
5. 确认音乐约 30 秒后自然结束，不循环。
6. 提醒中点击「跳过休息」并确认，确认音乐立即停止。
7. 再次触发提醒，等待提醒倒计时自然结束，确认音乐停止且不残留。
8. 关闭「提示音」开关，再次触发提醒，确认没有音乐。

## 回滚方案

- 如果 `AVAudioEngine` 兼容或稳定性有问题，回滚到原来的 `NSSound(named: "Glass")?.play()`。
- 如果音乐太吵，降低播放器内部音量参数。
- 如果 30 秒太长，保留播放器结构，将总时长调回 10-15 秒。
- 如果新增文件导致工程配置问题，移除 `ReminderMusicPlayer.swift` 的工程引用并恢复原有系统音效。

## 目标编辑文件清单
- `BackBreaker/ReminderMusicPlayer.swift`
- `BackBreaker/TimerViewModel.swift`
- `BackBreaker.xcodeproj/project.pbxproj`
- `.ai/project.md`
