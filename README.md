# 🖼️ Art Companion (AI 生图及创作学习助手)

[![Flutter](https://img.shields.io/badge/Platform-Flutter%20%7C%20Android-blue?logo=flutter&style=flat-square)](https://flutter.dev)
[![State Management](https://img.shields.io/badge/State-Riverpod%202.x-purple?style=flat-square)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-Drift%20%2F%20SQLite-orange?style=flat-square)](https://drift.simonbinder.eu)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

**Art Companion (AI 生图及创作学习助手)** 是一款专为 AI 创作者、设计师及产品经理打造的**本地优先 (Offline-First)、AI 辅助的生图管理与闭环学习工具**。

本项目基于 **Flutter** 技术栈开发，完整实现了从「灵感剪藏、素材提取、作战生图、缺陷量化、日历归档」到「Obsidian 本地第二大脑同步」的全生命周期闭环，旨在帮助用户在生图实践中不断积累提示词配方与避坑经验。

---

## 🗺️ 核心功能展示 (Features & Screenshots)

### 1. 项目控制台与灵感库 (Projects Hub & Inspirations)
项目大厅采用清晰的进行中/已结题分类看板，直观监控生图数、成本及平均评分；灵感收集箱支持瀑布流剪藏，并按照时间流（今天、昨天、更早）进行智能垂直分组。

| 项目大厅 (Projects Hub) | 灵感收集箱 (Inspirations) |
| :---: | :---: |
| <img src="assets/screenshots/projects_hub.jpg" width="300"> | <img src="assets/screenshots/inspirations_masonry.jpg" width="300"> |

### 2. 生图作战台与对话流 (AI Combat Studio)
高保真还原原型设计的 IM 对话流。支持智能提取灵感芯片（免输入积木式拼装提示词），打分低于3星时自动呼出多维缺陷标记（主体崩坏、理解偏差等），支持快捷微调、重新生成，以及生图参数（尺寸、画质）的悬浮抽屉配置。

| 对话工作流 (Chat View 1) | 作战台细节 (Chat View 2) |
| :---: | :---: |
| <img src="assets/screenshots/chat_studio_1.jpg" width="300"> | <img src="assets/screenshots/chat_studio_2.jpg" width="300"> |

### 3. 数据分析大脑与日历时间轴 (Analytics & Calendar History)
- **数据大脑**：基于 `CustomPainter` 自定义绘制的缺陷归因环形图，以及由多维方块分段堆叠构成的星级分布柱状图，直观展现创作质量趋势。
- **日历时间轴**：基于 `TableCalendar` 定制的 38x38px 圓角日期网格，根据生图频次展现渐变灰色密度；下方联动本日足迹时间轴，串联剪藏、生图、结题的完整生命周期。

| 数据分析页 (Analytics) | 日历时间轴 (Calendar) |
| :---: | :---: |
| <img src="assets/screenshots/analytics_dashboard.jpg" width="300"> | <img src="assets/screenshots/calendar_history.jpg" width="300"> |

### 4. Obsidian 同步网关与分享卡 (Sync Gate & Polaroid Card)
- **同步网关**：个人页提供折叠风「同步看板」，动态判断项目文件夹更新状态。支持配置提供商、API Key 及本地 Vault 绝对路径（全自动静默保存）。一键向 Obsidian 输出标准 MD 知识文件。
- **拍立得卡片**：支持将成果图、提示词配方、星级、避坑总结渲染为精美的“拍立得分享明信片”，一键导出至系统相册。

| 个人中心配置 (Profile) | 成果卡片导出 (Polaroid Card) |
| :---: | :---: |
| <img src="assets/screenshots/settings_profile.jpg" width="300"> | <img src="assets/screenshots/knowledge_share_card.jpg" width="300"> |

---

## 🛠️ 系统架构设计 (Architecture)

应用采用规范的 **MVVM (Model-View-ViewModel)** 架构，结合 **Repository** 模式进行多源数据隔离，保障本地优先的流畅体验：

```mermaid
graph TD
    subgraph View Layer
        V[UI Screens / Widgets]
    end
    
    subgraph State Management
        VM[Riverpod Notifiers / State Providers]
    end
    
    subgraph Repository Layer
        Repo[Data Repositories]
    end
    
    subgraph Data Sources
        DB[(Drift / SQLite DB)]
        API[Dio API Client]
        SP[(SharedPreferences)]
    end
    
    V -->|User Interactions| VM
    VM -->|Watch / Listen| V
    VM -->|Fetch / Mutate| Repo
    Repo --> DB
    Repo --> API
    Repo --> SP
```

- **状态管理**：使用 `flutter_riverpod` 实现细粒度的响应式状态监听与依赖注入，业务逻辑与 UI 渲染完全解耦。
- **数据持久化**：使用 `drift` 构建 SQLite 本地数据库，支持实体表联合查询、多表事务，保障零延迟的离线离线体验。
- **接口通信**：基于 `dio` 封装 OpenAI、Gemini 及 Stability AI 等主流大模型适配器，提供尺寸与质量的参数映射。

---

## 🚀 技术栈 (Tech Stack)

- **语言**：Dart 3.x
- **UI 框架**：Flutter 3.x (Material 3)
- **状态管理**：Riverpod 2.x
- **本地数据库**：Drift 2.x & SQLite
- **路由管理**：GoRouter
- **网络层**：Dio (拦截器、文件下载与持久化)
- **辅助库**：
  - `table_calendar` (多维日历网格)
  - `screenshot` & `gal` (拍立得卡片绘制与相册写入)
  - `file_picker` (Obsidian 文件夹选取)
  - `google_fonts` (高保真版式字族)

---

## 💻 快速开始 (Getting Started)

### 1. 环境依赖
确保您的开发环境已配置好 Flutter 3.19.x 或更高版本。

### 2. 获取代码与依赖安装
```bash
# 克隆仓库
git clone https://github.com/a1027504186/art-companion.git
cd art-companion

# 安装 Flutter 包依赖
flutter pub get
```

### 3. 生成本地数据库适配器代码
应用使用 Drift 驱动 SQLite。运行 `build_runner` 以自动生成持久化模型类：
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. 编译与运行
```bash
# 启动真机或模拟器调试运行
flutter run
```

---

## 📂 Obsidian 同步文档输出规范

点击同步后，应用会在您的 Obsidian 仓库中创建如下层级结构：
```text
[Obsidian Vault Root]/[自定义子目录]/
└── 项目_[项目名称]/
    ├── 项目复盘笔记.md    # 内含项目目标、思考日志、双星对照成品及 Obsidian callouts
    ├── 成品/             # 存放 4~5 星高清最终成果图
    └── 过程草稿/         # 存放 1~3 星的迭代测试草稿
```

---

## 📄 开源协议 (License)

本项目基于 [MIT License](LICENSE) 协议开源。
