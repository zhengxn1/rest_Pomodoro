# 提醒弹窗活泼气泡视觉升级技术规格书

## 目标
- 把提醒弹窗从偏严肃、死板的警报风格，升级为更开心、更活泼、更有陪伴感的休息提醒。
- 使用彩色字体、可爱文案、气泡字幕和轻量动效，让用户看到提醒时心情更好。
- 保持主次清楚：主提醒仍然清晰可读，气泡和滚动字幕只是辅助氛围。
- 不引入第三方库，不增加复杂架构，继续使用 SwiftUI 实现。

## 当前问题定位

当前提醒页在 `BackBreaker/ReminderView.swift` 中实现：

- 背景是接近黑色的纯色。
- 主文案和副文案都是白色文字。
- 滚动字幕只有横向轨道，透明度很低。
- 主体气质仍然像“警报页”，缺少轻松、可爱、开心的反馈。

当前文案在 `BackBreaker/ReminderCopy.swift` 中实现：

- `titles` 偏警示，例如「你已经坐了太久了」。
- `subtitles` 偏动作建议。
- `tickerCaptions` 偏功能提醒，例如「站起来」「离开屏幕」。

因此问题不是单点 bug，而是提醒弹窗的视觉语言和文案语气需要统一升级。

## 一次性解决方案

### 总体方向

将提醒页改为“开心休息派对”风格：

```text
第 1 层：柔和多彩背景
第 2 层：漂浮气泡字幕层
第 3 层：少量滚动字幕层
第 4 层：主内容层
第 5 层：倒计时、进度条、跳过按钮
```

注意：
- 不做满屏随机乱飞。
- 气泡使用固定位置、固定大小、缓慢上下浮动。
- 滚动字幕保留，但颜色和文案更活泼。
- 主内容仍然居中，最大、最清楚。

### 视觉风格

#### 背景

从单一深黑色改为柔和渐变：

```swift
LinearGradient(
    colors: [
        Color(red: 0.12, green: 0.10, blue: 0.23),
        Color(red: 0.18, green: 0.13, blue: 0.30),
        Color(red: 0.10, green: 0.18, blue: 0.25)
    ],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

理由：
- 仍然有足够对比度，主文案清楚。
- 比纯黑更温柔、更有情绪。

#### 主文案

主文案使用彩色渐变字体效果：

- 字号保持 56pt 左右。
- 使用 `LinearGradient` 作为文字前景。
- 颜色建议：粉色、黄色、薄荷绿、浅蓝。
- 保留阴影，确保可读。

#### 副文案

副文案使用更柔和的浅色：

- 字号 28pt。
- 颜色改为暖白或浅粉白。
- 保持稳定不动。

#### 倒计时和进度条

- 倒计时保持稳定，不做跳动动画。
- 进度条可以改成粉色到黄色渐变或浅色强调。
- 避免用户读不到剩余时间。

### 气泡字幕方案

新增一个 SwiftUI 子视图：

```swift
struct FloatingBubblesView: View
```

职责：
- 显示 6-8 个彩色气泡。
- 每个气泡里是一句短文案。
- 气泡固定在屏幕边缘和角落附近，避开主内容区。
- 气泡做轻微上下浮动和透明度变化。
- 气泡层禁用点击：`.allowsHitTesting(false)`。

气泡布局建议：

| 位置 | 文案示例 | 大小 | 颜色 |
|---|---|---|---|
| 左上 | 公主请起立 | 中 | 粉色 |
| 右上 | 公主辛苦了 | 中 | 黄色 |
| 左中 | 休息也很重要 | 小 | 薄荷绿 |
| 右中 | 伸个懒腰吧 | 小 | 浅蓝 |
| 左下 | 喝口水水 | 小 | 淡紫 |
| 右下偏上 | 肩颈放假啦 | 小 | 珊瑚粉 |

避免：
- 气泡不要盖住主文案中心。
- 气泡不要盖住右下角「跳过休息」按钮。
- 不使用旋转、弹跳、快速闪烁。

### 活泼文案

在 `ReminderCopy.swift` 新增：

```swift
static let playfulBubbleCaptions = [
    "公主请起立",
    "公主辛苦了",
    "休息也很重要",
    "伸个懒腰吧",
    "喝口水水",
    "肩颈放假啦",
    "眼睛看看远方",
    "今天也很棒"
]
```

同时将 `tickerCaptions` 扩展为更轻松的语气：

```swift
"公主请起立",
"放松一下",
"快乐休息中",
"身体要宠爱",
"离开屏幕啦"
```

注意：
- 文案可以可爱，但不要过长。
- 主提醒文案不全部改成可爱风，保留提醒强度。
- 气泡文案承担“开心感”，主文案承担“打断提醒”。

### 动效设计

#### 气泡动效

每个气泡：
- 初始位置固定。
- 垂直方向上下浮动 8-18pt。
- 动画周期 3-5 秒。
- 不同气泡使用不同延迟，避免同步机械感。

建议组件：

```swift
struct FloatingBubble: View {
    let text: String
    let color: Color
    let fontSize: CGFloat
    let animationDelay: Double
}
```

#### 滚动字幕

保留 `ScrollingCaptionsView`，但做轻微升级：
- 字体颜色从纯白低透明改为柔和彩色低透明。
- 轨道最多仍然 3 条。
- 不增加更多轨道。

### 防凌乱规则

1. 主文案区域中间 50% 宽度、40% 高度保持干净。
2. 气泡最多 8 个。
3. 同一时间只有气泡缓慢浮动和字幕横向滚动两类动效。
4. 不做粒子、爆炸、闪烁、随机跳动。
5. 气泡颜色控制在 5-6 种，透明度统一。
6. 气泡和字幕都 `.allowsHitTesting(false)`。
7. 跳过按钮仍在最上层，永远可点击。

## 影响范围

| 文件 | 原因 |
|---|---|
| `BackBreaker/ReminderView.swift` | 增加彩色背景、渐变主标题、气泡字幕层、彩色滚动字幕 |
| `BackBreaker/ReminderCopy.swift` | 新增活泼气泡文案，扩展滚动字幕文案 |
| `.ai/project.md` | 记录本次视觉升级和验证命令 |

## 契约设计

### 数据

在 `ReminderCopy.swift` 新增：

```swift
static let playfulBubbleCaptions: [String]
```

更新：

```swift
static let tickerCaptions: [String]
```

不修改：
- `titles`
- `subtitles`
- `randomTitle()`
- `randomSubtitle()`

兼容策略：
- 计时状态机不变。
- 提醒窗口打开/关闭逻辑不变。
- 紧急退出逻辑不变。

### 接口

不新增网络接口。

新增内部 SwiftUI 组件：

```swift
struct FloatingBubblesView: View
struct FloatingBubble: View
```

可选新增：

```swift
struct PlayfulReminderBackground: View
```

用于把背景渐变从 `ReminderView` 中拆出来，减少主视图拥挤。

### 界面

`ReminderView` 层级调整为：

```swift
ZStack(alignment: .bottomTrailing) {
    PlayfulReminderBackground()

    FloatingBubblesView()
        .allowsHitTesting(false)

    ScrollingCaptionsView()
        .allowsHitTesting(false)

    mainContent

    skipButton
}
```

主内容变化：
- 主文案改为彩色渐变文字。
- 主内容背景保持轻微半透明深色，确保可读。
- 副文案保持稳定。
- 进度条使用更活泼的 tint，例如粉色或黄色。

## 实施步骤

1. 在 `ReminderCopy.swift` 新增 `playfulBubbleCaptions`。
2. 在 `ReminderCopy.swift` 扩展 `tickerCaptions`，加入更可爱的短文案。
3. 在 `ReminderView.swift` 新增 `PlayfulReminderBackground`。
4. 在 `ReminderView.swift` 新增 `FloatingBubblesView`。
5. 在 `ReminderView.swift` 新增 `FloatingBubble`。
6. 将 `ReminderView` 顶层背景从纯色改为 `PlayfulReminderBackground()`。
7. 将 `FloatingBubblesView()` 插入到背景层和滚动字幕层之间，并禁用点击。
8. 将主文案改为彩色渐变文字效果。
9. 将进度条 tint 改为更活泼但清晰的颜色。
10. 确认「跳过休息」按钮仍在最上层。
11. 在 `.ai/project.md` 追加本次变更日志。

## 验证方式

### 命令验证

```bash
swiftc -typecheck -target arm64-apple-macos12.0 BackBreaker/*.swift
xcodebuild -project BackBreaker.xcodeproj -scheme BackBreaker -configuration Debug -destination 'platform=macOS' build
```

### 人工验证

1. 选择 `30秒`，点击开始专注。
2. 等提醒弹窗出现。
3. 确认背景不再是纯黑死板风格，而是柔和多彩渐变。
4. 确认能看到气泡文案，例如「公主请起立」「公主辛苦了」。
5. 确认气泡不遮挡主标题、副标题、倒计时、进度条。
6. 确认主标题仍然最大、最清楚。
7. 确认滚动字幕和气泡动效不凌乱。
8. 点击「跳过休息」，确认二次确认仍可正常出现。
9. 等提醒倒计时结束，确认窗口仍能自动关闭。

## 回滚方案

- 如果气泡显得太多或太乱，先将气泡数量从 8 个降为 5 个。
- 如果主文案不够清楚，提高主内容背景透明度或降低气泡透明度。
- 如果动画性能不好，保留气泡但关闭浮动动画。
- 如果整体风格不喜欢，只移除 `FloatingBubblesView` 和渐变标题，保留原滚动字幕层。

## 目标编辑文件清单
- `BackBreaker/ReminderView.swift`
- `BackBreaker/ReminderCopy.swift`
- `.ai/project.md`
