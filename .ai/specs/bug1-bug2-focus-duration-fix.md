# BUG-1/BUG-2 专注时长修复技术规格书

## 目标
- 修复 BUG-1：主窗口里「专注时长」文字被分段选择器挤压、遮挡或看不清。
- 修复 BUG-2：给专注时长增加 `30 秒` 测试选项，方便快速验证提醒流程。
- 一次性解决时长单位问题：专注时长内部统一按「秒」保存和计算，避免把 `30 秒` 错当成 `30 分钟`。
- 保持项目简单，不引入新库、不新增复杂架构。

## 问题定位

### BUG-1 文字被遮挡

定位文件：`BackBreaker/MainView.swift`

当前代码：

```swift
Picker("专注时长", selection: $viewModel.settings.focusMinutes) {
    ForEach(viewModel.focusOptions, id: \.self) { minute in
        Text("\(minute) 分钟").tag(minute)
    }
}
.pickerStyle(.segmented)
```

原因：
- macOS SwiftUI 的 segmented `Picker` 在小窗口内会把 label 和分段控件排在同一行。
- 当前主窗口固定为 `400 x 500 pt`，可用宽度约为 `344 pt`。
- 「专注时长」四个字和多个分段按钮同时挤在一行，导致 label 被压缩或遮挡。
- BUG-2 增加 `30 秒` 后选项数量从 5 个变 6 个，如果仍保持同一行 label + segmented，遮挡会更明显。

### BUG-2 增加 30 秒选项

定位文件：
- `BackBreaker/SettingsStore.swift`
- `BackBreaker/TimerViewModel.swift`
- `BackBreaker/MainView.swift`

当前问题：
- `AppSettings.focusMinutes` 的字段名和含义都是「分钟」。
- `TimerViewModel` 多处用 `settings.focusMinutes * 60` 计算秒数。
- 如果直接把 `30` 放入现有选项，程序会理解为 `30 分钟`，不能实现 `30 秒` 测试。

## 一次性解决方案

### 总体方案
- 把专注时长的数据源从 `focusMinutes: Int` 改为 `focusDurationSeconds: Int`。
- 专注时长选项改为秒数数组：
  - `30` 秒
  - `15 * 60` 秒
  - `25 * 60` 秒
  - `30 * 60` 秒
  - `45 * 60` 秒
  - `60 * 60` 秒
- UI 上显示友好标签：
  - `30秒`
  - `15分`
  - `25分`
  - `30分`
  - `45分`
  - `60分`
- 主窗口设置区改成「标签在上、控件在下」的垂直布局，避免 label 和 segmented 控件互相抢宽度。
- `UserDefaults` 新增 key：`focusDurationSeconds`。
- 兼容旧 key：如果老用户已有 `focusMinutes`，首次读取时把旧分钟值迁移成秒数。

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreaker/SettingsStore.swift` | 将专注时长持久化从分钟改为秒，并兼容旧设置 |
| `BackBreaker/TimerViewModel.swift` | 将专注倒计时计算改为直接使用秒数 |
| `BackBreaker/MainView.swift` | 修复设置区布局遮挡，并显示 30 秒选项 |
| `BUGS.md` | 修复完成后更新 BUG-1、BUG-2 状态 |
| `.ai/project.md` | 记录本次修复和验证命令 |

## 契约设计

### 数据

#### AppSettings

修改前：

```swift
var focusMinutes: Int
```

修改后：

```swift
var focusDurationSeconds: Int
```

默认值：

```swift
focusDurationSeconds = 25 * 60
```

提醒时长暂时不改，仍保持分钟：

```swift
var reminderMinutes: Int
```

原因：
- BUG 只要求专注时长支持 `30 秒`。
- 提醒时长仍是 `1 / 3 / 5 分钟`，没有必要一起改，避免扩大影响面。

### UserDefaults

新增 key：

```swift
focusDurationSeconds
```

保留旧 key 读取兼容：

```swift
focusMinutes
```

读取逻辑：
1. 优先读取 `focusDurationSeconds`。
2. 如果不存在，则读取旧的 `focusMinutes`。
3. 如果旧的 `focusMinutes` 是合法值 `15 / 25 / 30 / 45 / 60`，转换成秒。
4. 如果都不存在或非法，使用默认 `25 * 60`。

### 专注时长选项

在 `TimerViewModel` 中提供给 UI：

```swift
let focusOptions = [30, 900, 1500, 1800, 2700, 3600]
```

新增格式化方法：

```swift
func focusOptionLabel(_ seconds: Int) -> String
```

显示规则：
- 小于 60 秒：显示 `30秒`
- 大于等于 60 秒：显示 `15分`、`25分`

### 界面

主窗口设置区从当前这种隐式 label 形式：

```swift
Picker("专注时长", ...)
```

改成显式垂直结构：

```swift
VStack(alignment: .leading) {
    Text("专注时长")
    Picker("", selection: ...) { ... }
        .labelsHidden()
        .pickerStyle(.segmented)
}
```

提醒时长也使用同样结构：

```swift
Text("提醒时长")
Picker("", selection: ...) { ... }
```

这样两个设置项视觉一致，也能彻底避免左侧文字被遮挡。

## 实施步骤

1. 在 `SettingsStore.swift` 中把 `AppSettings.focusMinutes` 改为 `focusDurationSeconds`。
2. 在 `SettingsStore.swift` 中新增 `focusDurationSeconds` key，同时保留旧 `focusMinutes` key 做迁移读取。
3. 在 `SettingsStore.swift` 中把合法专注选项改为 `[30, 900, 1500, 1800, 2700, 3600]`。
4. 在 `TimerViewModel.swift` 中把所有 `settings.focusMinutes * 60` 改为 `settings.focusDurationSeconds`。
5. 在 `TimerViewModel.swift` 中把 `focusOptions` 改为秒数数组，并新增 `focusOptionLabel(_:)`。
6. 在 `MainView.swift` 中把专注时长 Picker 的绑定改为 `$viewModel.settings.focusDurationSeconds`。
7. 在 `MainView.swift` 中将设置区改为显式 label + labelsHidden Picker 的垂直布局。
8. 在 `BUGS.md` 中将 BUG-1、BUG-2 状态更新为处理中或已修复，按实际验证结果填写。
9. 在 `.ai/project.md` 中追加本次修复说明和验证命令。

## 验证方式

### 命令验证

```bash
swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift
xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build
```

### 人工验证

1. 打开 App 主窗口。
2. 检查「专注时长」四个字完整可见，没有被分段控件遮挡。
3. 检查专注时长选项包含 `30秒 / 15分 / 25分 / 30分 / 45分 / 60分`。
4. 选择 `30秒`，点击「开始专注」。
5. 确认倒计时从 `00:30` 开始。
6. 等 30 秒归零，确认全屏提醒窗口弹出。
7. 退出重启 App，确认上次选择的 `30秒` 能被保存和恢复。
8. 切换到 `25分` 后重启，确认显示和倒计时恢复为 `25:00`。

## 回滚方案

- 如果新增秒数模型导致倒计时异常，回滚 `SettingsStore.swift` 和 `TimerViewModel.swift` 到分钟模型。
- 如果 UI 布局不满意，只回滚 `MainView.swift` 的设置区结构，不影响计时逻辑。
- 如果 UserDefaults 迁移出现问题，删除 `focusDurationSeconds` key 后 App 会回到默认 `25 分钟`。

## 目标编辑文件清单
- `BackBreaker/SettingsStore.swift`
- `BackBreaker/TimerViewModel.swift`
- `BackBreaker/MainView.swift`
- `BUGS.md`
- `.ai/project.md`
