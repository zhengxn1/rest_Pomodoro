# BackBreaker P0 桌面番茄钟技术规格书

## 目标
- 交付第一版 macOS 久坐打断器，只实现 `TASKS.md` 中 P0 功能。
- 用户可以设置专注时长、提醒持续时间和提示音开关，点击开始后进行倒计时。
- 倒计时结束后弹出全屏强制提醒窗口，窗口不容易误关，倒计时结束后自动关闭。
- 紧急情况下允许通过「跳过休息」二次确认关闭提醒。
- 项目结构保持简单，适合 0 基础新手理解、运行和后续修改。

## 已读文档与约束
- 已读 `DESIGN.md`：产品定位为 macOS 久坐打断器，核心不是普通提醒，而是强制打断。
- 已读 `TASKS.md`：技术栈为 Swift + SwiftUI，macOS 12+，无需后端，无需数据库。
- 未发现 `.ai/project.md`：当前没有额外项目约束文件，本规格按 `DESIGN.md` 与 `TASKS.md` 收敛。
- 第一版只做 P0，不做 P1/P2：不做居中弹窗模式、自动下一轮、Dock 右键菜单、今日轮次统计、正式图标、历史统计。

## 技术方案

### 技术栈
- 语言：Swift
- UI：SwiftUI
- macOS 能力桥接：AppKit
- 本地设置：UserDefaults
- 计时：Timer + 状态模型
- 提示音：NSSound
- 最低系统版本：macOS 12.0

### 为什么这样选
- SwiftUI 负责主窗口和提醒窗口内容，写法更直观，适合新手。
- AppKit 只负责 SwiftUI 不擅长的 macOS 窗口控制，例如全屏覆盖、窗口层级、防误关。
- 不引入数据库、后端、第三方库，降低安装和理解成本。

## 项目架构

建议创建一个普通 Xcode macOS App 项目，目录保持扁平：

```text
BackBreaker/
  BackBreakerApp.swift
  AppDelegate.swift
  TimerViewModel.swift
  MainView.swift
  ReminderView.swift
  ReminderWindow.swift
  SettingsStore.swift
  ReminderCopy.swift
  Assets.xcassets/
```

### 文件职责

| 文件 | 职责 |
|---|---|
| `BackBreakerApp.swift` | App 入口，挂载 SwiftUI 主窗口，连接 AppDelegate |
| `AppDelegate.swift` | 控制 Dock 关闭后继续运行、主窗口显示隐藏、App 生命周期 |
| `TimerViewModel.swift` | 计时器状态机、开始/暂停/继续/重置、触发提醒 |
| `MainView.swift` | 主窗口界面：状态、倒计时、设置控件、操作按钮 |
| `ReminderView.swift` | 提醒窗口界面：随机文案、倒计时、进度条、跳过休息按钮 |
| `ReminderWindow.swift` | AppKit 独立全屏窗口、防误关事件拦截、窗口关闭控制 |
| `SettingsStore.swift` | UserDefaults 读写：专注时长、提醒时长、提示音开关 |
| `ReminderCopy.swift` | 主文案和副文案数组，提供随机抽取 |
| `Assets.xcassets/` | App 图标占位资源 |

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreakerApp.swift` | 创建 macOS SwiftUI 应用入口 |
| `AppDelegate.swift` | 实现 Dock 图标存在、关闭主窗口后继续运行 |
| `TimerViewModel.swift` | 实现 P0 核心计时状态机 |
| `MainView.swift` | 实现主窗口布局、设置控件和操作按钮 |
| `ReminderView.swift` | 实现提醒窗口内容、倒计时和紧急退出入口 |
| `ReminderWindow.swift` | 实现全屏遮罩、窗口层级、防误关 |
| `SettingsStore.swift` | 实现 UserDefaults 设置持久化 |
| `ReminderCopy.swift` | 保存随机主文案和副文案 |
| `Assets.xcassets` | 放置 App 图标占位 |

## 契约设计

### 数据

#### TimerState

```swift
enum TimerState {
    case idle
    case focusing
    case paused
    case reminding
}
```

界面显示映射：

| 状态 | 中文显示 | 主窗口按钮 |
|---|---|---|
| `idle` | 待开始 | 开始专注 |
| `focusing` | 专注中 | 暂停、重置 |
| `paused` | 已暂停 | 继续专注、重置 |
| `reminding` | 提醒中 | 主窗口隐藏，不显示按钮 |

#### Settings

| 字段 | 类型 | 默认值 | 可选值 |
|---|---|---|---|
| `focusMinutes` | `Int` | `25` | `15, 25, 30, 45, 60` |
| `reminderMinutes` | `Int` | `3` | `1, 3, 5` |
| `soundEnabled` | `Bool` | `true` | `true / false` |

UserDefaults Key：

| Key | 说明 |
|---|---|
| `focusMinutes` | 专注分钟数 |
| `reminderMinutes` | 提醒分钟数 |
| `soundEnabled` | 是否播放提示音 |

#### TimerViewModel Published 字段

| 字段 | 类型 | 用途 |
|---|---|---|
| `state` | `TimerState` | 驱动主窗口按钮和状态文字 |
| `remainingFocusSeconds` | `Int` | 主窗口倒计时 |
| `remainingReminderSeconds` | `Int` | 提醒窗口倒计时 |
| `settings` | `Settings` | 当前设置 |
| `currentTitle` | `String` | 随机主提醒文案 |
| `currentSubtitle` | `String` | 随机副提醒文案 |

### 接口

本项目没有网络接口和后端接口。内部使用方法契约：

| 方法 | 所属文件 | 行为 |
|---|---|---|
| `startFocus()` | `TimerViewModel.swift` | 按当前设置开始专注倒计时 |
| `pauseFocus()` | `TimerViewModel.swift` | 暂停专注倒计时 |
| `resumeFocus()` | `TimerViewModel.swift` | 继续专注倒计时 |
| `reset()` | `TimerViewModel.swift` | 停止计时并恢复待开始 |
| `startReminder()` | `TimerViewModel.swift` | 进入提醒状态，随机文案，播放提示音，打开提醒窗口 |
| `finishReminder()` | `TimerViewModel.swift` | 提醒倒计时结束，关闭提醒窗口，回到待开始 |
| `skipReminder()` | `TimerViewModel.swift` | 二次确认后跳过提醒，关闭提醒窗口，回到待开始 |
| `showReminderWindow()` | `ReminderWindow.swift` | 创建并显示全屏提醒窗口 |
| `closeReminderWindow()` | `ReminderWindow.swift` | 主动关闭提醒窗口 |

### 界面

#### 主窗口

- 固定尺寸：400 x 500 pt。
- 不可缩放。
- 四个区域：
  - 顶部：状态标签，「待开始 / 专注中 / 已暂停」。
  - 中部：大号倒计时，例如 `24:59`，字号不低于 72pt。
  - 下部：专注时长 Picker、提醒持续时间 Picker、提示音 Toggle。
  - 底部：根据状态切换按钮。
- 专注中时设置控件禁用，避免计时中途改配置造成新手困惑。

#### 提醒窗口

- 独立 `NSWindow`，不是普通 SwiftUI sheet。
- 全屏遮罩模式，覆盖当前主屏幕。
- 窗口级别使用高层级，确保盖住其他应用窗口。
- 显示内容：
  - 随机主文案，字号不低于 48pt。
  - 随机副文案，字号不低于 24pt。
  - 横向进度条，从满到空。
  - 剩余时间文字，例如 `3 分 00 秒后自动关闭`。
  - 右下角低对比度「跳过休息」按钮。

#### 防误关

- 不提供普通关闭按钮。
- 禁止拖动、缩放、最小化。
- 拦截 Esc。
- 拦截 Cmd+W。
- 鼠标点击窗口背景不关闭。
- 只有两种关闭路径：
  - 提醒倒计时自然结束。
  - 点击「跳过休息」并在二次确认里选择「跳过」。

## 状态流

```text
待开始
  └─ 点击开始专注
      ↓
专注中
  ├─ 点击暂停 → 已暂停
  ├─ 点击重置 → 待开始
  └─ 倒计时归零 → 提醒中
                    ├─ 提醒倒计时结束 → 待开始
                    └─ 二次确认跳过 → 待开始

已暂停
  ├─ 点击继续专注 → 专注中
  └─ 点击重置 → 待开始
```

## P0 实施步骤

1. 创建 Xcode macOS SwiftUI 项目，设置 Bundle ID、macOS 12.0、App 图标占位。
2. 创建 `SettingsStore`，完成 UserDefaults 默认值、读取、保存。
3. 创建 `TimerViewModel`，先完成专注倒计时状态机。
4. 创建 `MainView`，完成固定窗口主界面、Picker、Toggle、动态按钮。
5. 接入主窗口尺寸和不可缩放配置。
6. 创建 `ReminderCopy`，录入 `DESIGN.md` 第五节文案。
7. 创建 `ReminderWindow`，用 `NSWindow` 显示全屏提醒遮罩。
8. 创建 `ReminderView`，显示提醒文案、提醒倒计时、进度条、跳过休息按钮。
9. 实现防误关：禁用关闭能力，拦截 Esc、Cmd+W、背景点击。
10. 接入提示音：专注倒计时归零后，如果开关开启则播放系统音效。
11. 接入关闭主窗口后继续运行：用户关闭主窗口时 App 不退出，Dock 图标仍保留。
12. 完整人工验证 P0 流程。

## 验证方式

### 编译验证

- 在 Xcode 中选择 macOS App scheme。
- 运行 `Product > Build`。
- 运行 `Product > Run`。

### 人工验证清单

| 场景 | 期望结果 |
|---|---|
| 首次启动 | 默认专注 25 分钟、提醒 3 分钟、提示音开启 |
| 修改设置后重启 | 设置仍然保留 |
| 点击开始 | 状态变为专注中，倒计时每秒减少 |
| 专注中点击暂停 | 状态变为已暂停，倒计时停止 |
| 已暂停点击继续 | 状态变为专注中，倒计时继续 |
| 点击重置 | 状态回到待开始，倒计时恢复当前专注时长 |
| 专注倒计时归零 | 主窗口隐藏或不作为主要焦点，提醒窗口全屏弹出 |
| 提醒出现时按 Esc | 窗口不关闭 |
| 提醒出现时按 Cmd+W | 窗口不关闭 |
| 提醒出现时点击背景 | 窗口不关闭 |
| 提醒倒计时结束 | 提醒窗口关闭，主窗口恢复，状态回到待开始 |
| 点击跳过休息 | 出现二次确认 |
| 二次确认点继续休息 | 回到提醒窗口，倒计时继续 |
| 二次确认点跳过 | 提醒窗口关闭，状态回到待开始 |
| 关闭主窗口 | App 不退出，Dock 图标仍存在 |

## 回滚方案

- 如果提醒窗口实现失败，先回滚 `ReminderWindow.swift` 与 `ReminderView.swift`，保留主窗口计时器。
- 如果计时状态异常，优先回滚 `TimerViewModel.swift` 到上一版可运行状态。
- 如果 UserDefaults 设置异常，删除相关 key 后恢复默认值。
- 如果 AppKit 桥接导致启动失败，临时移除 AppDelegate 和提醒窗口调用，确认 SwiftUI 主窗口可运行。

## 新手开发建议

- 先让主窗口倒计时跑起来，再做提醒窗口。
- 每完成一个小功能就运行一次，不要等全部写完再调试。
- 先用较短测试时间，例如把 25 分钟临时改成 10 秒，验证提醒流程后再恢复。
- 不要第一版同时做 P1 的 Dock 右键菜单、动画、统计，否则会把核心逻辑变复杂。
- 遇到 SwiftUI 做不了的窗口控制时，只把那一小块交给 AppKit，不要把整个界面都改成 AppKit。

## 目标编辑文件清单
- `BackBreaker/BackBreakerApp.swift`
- `BackBreaker/AppDelegate.swift`
- `BackBreaker/TimerViewModel.swift`
- `BackBreaker/MainView.swift`
- `BackBreaker/ReminderView.swift`
- `BackBreaker/ReminderWindow.swift`
- `BackBreaker/SettingsStore.swift`
- `BackBreaker/ReminderCopy.swift`
- `BackBreaker/Assets.xcassets`
