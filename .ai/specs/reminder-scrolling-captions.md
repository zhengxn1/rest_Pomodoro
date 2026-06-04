# 提醒弹窗滚动字幕技术规格书

## 目标
- 在提醒弹窗出现时增加多条文字字幕滚动效果。
- 字幕要有主次层级：主文案仍然是页面视觉中心，滚动字幕只作为辅助氛围和强化提醒。
- 字幕不能凌乱，不能遮挡主文案、副文案、倒计时、进度条和「跳过休息」按钮。
- 保持第一版项目结构简单，只使用 SwiftUI，不引入第三方动画库。

## 当前问题定位

当前提醒弹窗由 `BackBreaker/ReminderView.swift` 实现：

```swift
ZStack(alignment: .bottomTrailing) {
    Color(...)

    VStack(spacing: 34) {
        Text(viewModel.currentTitle)
        Text(viewModel.currentSubtitle)
        ProgressView(...)
        Text(viewModel.formattedReminderCountdown)
    }

    Button("跳过休息") { ... }
}
```

现状：
- 页面只有一组主文案 + 副文案，视觉比较静态。
- 如果直接给很多文字都加动画，会和主文案抢注意力，造成混乱。
- 如果字幕不分区域，可能遮挡倒计时、进度条或右下角跳过按钮。

## 一次性解决方案

### 总体设计

把提醒弹窗分成三层：

```text
第 1 层：深色背景
第 2 层：滚动字幕背景层，弱对比、固定轨道、循环移动
第 3 层：主内容层，主文案、副文案、进度条、倒计时、跳过按钮
```

主内容层永远最重要，滚动字幕层只做辅助。

### 视觉层级

| 元素 | 层级 | 样式 |
|---|---|---|
| 主文案 | 最高 | 居中，56pt，白色，高权重 |
| 副文案 | 次高 | 居中，28pt，白色 82% 透明度 |
| 倒计时/进度条 | 次高 | 居中，稳定不动 |
| 滚动字幕 | 背景辅助 | 低透明度，18-26pt，固定轨道横向滚动 |
| 跳过休息 | 功能按钮 | 右下角，低对比但可点击 |

### 滚动字幕内容

从现有 `ReminderCopy` 中新增一组短字幕：

```swift
static let tickerCaptions = [
    "站起来",
    "离开屏幕",
    "活动肩颈",
    "喝一杯水",
    "看向远处",
    "深呼吸",
    "走两步",
    "休息一下"
]
```

原则：
- 每条字幕短，不超过 6 个中文字符。
- 不使用长句，避免阅读压力。
- 不使用太多 emoji，避免画面碎。

### 动效方案

新增一个 SwiftUI 子视图：

```swift
struct ScrollingCaptionsView: View
```

职责：
- 渲染 3 条横向字幕轨道。
- 每条轨道显示若干短字幕，重复排列。
- 每条轨道用不同速度和方向移动，但速度差异要小。
- 整体透明度低，放在主内容背后。

建议轨道：

| 轨道 | 位置 | 字号 | 透明度 | 方向 | 速度 |
|---|---|---|---|---|---|
| 上轨道 | 屏幕上 20%-30% | 22pt | 0.16 | 左移 | 28 秒循环 |
| 中轨道 | 屏幕中下 55%-65% | 26pt | 0.12 | 右移 | 34 秒循环 |
| 下轨道 | 屏幕下 75%-82% | 18pt | 0.10 | 左移 | 30 秒循环 |

不要在主文案正中间堆太多轨道。中轨道可以更淡，避免抢主标题。

### 防凌乱规则

1. 字幕只横向滚动，不做旋转、跳动、缩放。
2. 最多 3 条轨道。
3. 轨道之间垂直距离固定。
4. 字幕透明度低于主内容。
5. 字幕不响应点击，不影响「跳过休息」按钮。
6. 主内容层加一个轻微深色遮罩背景区域或阴影，确保主文案永远清楚。
7. 字幕使用 `.allowsHitTesting(false)`，避免挡住按钮点击。

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreaker/ReminderView.swift` | 增加滚动字幕背景层和字幕子视图 |
| `BackBreaker/ReminderCopy.swift` | 新增滚动字幕短文案数组 |
| `.ai/project.md` | 记录本次提醒弹窗视觉增强和验证命令 |

## 契约设计

### 数据

在 `ReminderCopy.swift` 新增：

```swift
static let tickerCaptions: [String]
```

不改现有：
- `titles`
- `subtitles`
- `randomTitle()`
- `randomSubtitle()`

兼容策略：
- 现有随机主文案和副文案逻辑不变。
- 字幕文案只作为展示数据，不参与状态机和计时逻辑。

### 接口

不新增网络接口。

新增内部 SwiftUI 组件：

```swift
struct ScrollingCaptionsView: View
```

建议内部拆分：

```swift
struct ScrollingCaptionRow: View
```

参数：

```swift
let captions: [String]
let fontSize: CGFloat
let opacity: Double
let duration: Double
let reverse: Bool
```

### 界面

`ReminderView` 的 `ZStack` 层级调整为：

```swift
ZStack(alignment: .bottomTrailing) {
    background
    ScrollingCaptionsView()
        .allowsHitTesting(false)
    mainContent
    skipButton
}
```

主内容仍保持当前布局：
- 主文案居中。
- 副文案居中。
- 进度条和倒计时居中。
- 跳过休息在右下角。

滚动字幕只在背景层出现，不改变倒计时和提醒关闭逻辑。

## 实施步骤

1. 在 `ReminderCopy.swift` 增加 `tickerCaptions` 短文案数组。
2. 在 `ReminderView.swift` 新增 `ScrollingCaptionsView`。
3. 在 `ReminderView.swift` 新增 `ScrollingCaptionRow`，使用 `@State` 控制横向 offset。
4. 用 `.animation(.linear(duration: duration).repeatForever(autoreverses: false), value: isAnimating)` 实现循环滚动。
5. 将 `ScrollingCaptionsView` 插入 `ReminderView` 的背景层，位于背景色之上、主内容之下。
6. 给滚动字幕层加 `.allowsHitTesting(false)`，确保不影响按钮。
7. 保持主文案、副文案、倒计时、跳过按钮的现有功能不变。
8. 在 `.ai/project.md` 追加本次变更日志。

## 验证方式

### 命令验证

```bash
swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift
xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build
```

### 人工验证

1. 选择 `30秒` 专注时长，点击开始。
2. 等提醒弹窗出现。
3. 确认主文案仍然最醒目，滚动字幕没有抢主文案。
4. 确认字幕最多 3 条轨道，横向匀速移动，不旋转、不跳动。
5. 确认滚动字幕不遮挡倒计时、进度条和「跳过休息」按钮。
6. 点击「跳过休息」，确认按钮仍可点击并出现二次确认。
7. 等提醒倒计时结束，确认窗口仍能自动关闭。

## 回滚方案

- 如果字幕效果显得凌乱，只删除 `ScrollingCaptionsView` 插入点，保留 `ReminderCopy.tickerCaptions` 不影响主流程。
- 如果动画导致性能问题，降低轨道数量到 2 条，或增大循环时长。
- 如果主文案可读性下降，提高主内容遮罩/阴影，或进一步降低字幕透明度。

## 目标编辑文件清单
- `BackBreaker/ReminderView.swift`
- `BackBreaker/ReminderCopy.swift`
- `.ai/project.md`
