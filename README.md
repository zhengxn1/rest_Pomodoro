# 🍅 BackBreaker — 久坐打断器

> 比番茄钟更强的起身提醒。时间到了，你必须站起来。

---

## 这是什么

BackBreaker 是一款运行在 macOS 上的久坐打断器。

和普通番茄钟不同，时间到了之后它不只是弹一个通知——它会弹出一个**无法随手关掉的全屏提醒窗口**，逼你真的离开椅子。窗口会在你设定的时间后自动消失。

**为什么做这个**：长时间久坐导致颈椎和后背疼痛，普通番茄钟的提醒太容易被点掉，所以需要一个「强制打断」而不只是「轻轻提醒」的工具。

---

## 系统要求

- macOS 12.0（Monterey）或更高版本
- Apple Silicon 或 Intel Mac 均可

---

## 安装

1. 下载最新版本的 `BackBreaker.dmg`
2. 打开 dmg，将 `BackBreaker.app` 拖入 `Applications` 文件夹
3. 双击打开

> **首次打开提示**：macOS 可能会提示「无法验证开发者」。解决方法：前往「系统设置 → 隐私与安全性」，点击「仍要打开」即可。

---

## 使用方法

### 基本流程

1. 打开 BackBreaker，设置**专注时长**（默认 25 分钟）
2. 设置**提醒持续时间**（默认 3 分钟）
3. 点击「**开始专注**」
4. 专心工作，软件在后台计时
5. 时间到了，全屏提醒窗口自动弹出
6. **站起来活动**，窗口在倒计时结束后自动关闭

### 按钮说明

| 按钮 | 作用 |
|------|------|
| 开始专注 | 开始计时 |
| 暂停 | 暂时停止计时（临时离开时用） |
| 继续专注 | 从暂停处继续 |
| 重置 | 清空当前计时，回到待机 |

### 提醒窗口

- 提醒窗口**无法通过点击、Esc、Cmd+W 关闭**，这是故意的
- 倒计时结束后窗口**自动关闭**，不需要你做任何操作
- 如果有紧急情况，点击右下角「**跳过休息**」按钮，二次确认后可强制关闭

### 设置项

| 设置 | 选项 |
|------|------|
| 专注时长 | 15 / 25 / 30 / 45 / 60 分钟 |
| 提醒持续时间 | 1 / 3 / 5 分钟 |
| 提示音 | 开 / 关 |

---

## 开发者：如何在本地运行

### 环境要求

- Xcode 14.0 或更高版本
- macOS 12.0+

### 运行步骤

```bash
# 克隆项目
git clone https://github.com/yourname/backbreaker.git
cd backbreaker

# 用 Xcode 打开
open BackBreaker.xcodeproj
```

在 Xcode 中：

1. 选择顶部 Scheme 为 `BackBreaker`
2. 目标设备选择 `My Mac`
3. 点击运行（`Cmd+R`）

### 项目结构

```
BackBreaker/
├── BackBreakerApp.swift      # App 入口
├── ContentView.swift         # 主窗口 UI
├── TimerViewModel.swift      # 计时器核心逻辑
├── AlertWindowController.swift  # 提醒窗口控制
├── AlertView.swift           # 提醒窗口 UI
├── SettingsStore.swift       # 设置持久化
└── Assets.xcassets/          # 图标和资源
```

### 打包发布

```
Xcode → Product → Archive → Distribute App → Direct Distribution
```

导出 `.app` 后，用 `create-dmg` 工具打包成 dmg：

```bash
brew install create-dmg
create-dmg BackBreaker.dmg BackBreaker.app
```

---

## 项目文档

| 文件 | 内容 |
|------|------|
| [DESIGN.md](./DESIGN.md) | 产品设计文档（目标、页面结构、交互流程、文案） |
| [TASKS.md](./TASKS.md) | 开发任务清单（P0/P1/P2 分级） |
| [BUGS.md](./BUGS.md) | Bug 记录与跟踪 |
| [README.md](./README.md) | 本文件 |

---

## 版本记录

| 版本 | 状态 | 说明 |
|------|------|------|
| V1.0 | 🚧 开发中 | MVP，核心功能 |
| V1.1 | 📋 规划中 | 体验优化，见 TASKS.md P1 |
| V2.0 | 💡 构想中 | 扩展功能，见 TASKS.md P2 |

---

## 常见问题

**Q：提醒窗口弹出后我怎么关掉？**  
A：不需要手动关，它会在倒计时结束后自动消失。如果真的很紧急，点右下角「跳过休息」。

**Q：关掉主窗口之后计时还在跑吗？**  
A：是的，关掉主窗口不会停止计时。App 仍在 Dock 栏运行，时间到了依然会弹出提醒。

**Q：我能把提醒时间设置得更短吗？**  
A：目前最短是 1 分钟。如果觉得太长，选 1 分钟即可。

**Q：第一次打开提示「无法验证开发者」怎么办？**  
A：前往「系统设置 → 隐私与安全性」，滚动到下方，点击「仍要打开 BackBreaker」。

---

_你的颈椎比你的 deadline 更重要。_
