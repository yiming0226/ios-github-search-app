# ios-github-search — GitHub 用户搜索与仓库收藏 App

基于 UIKit + MVVM 的 iOS 作业项目。使用 GitHub 公开 API 按用户名搜索用户、浏览仓库、收藏仓库，并支持本地持久化。

## 目录

- [功能概览](#功能概览)
- [功能截图](#功能截图)
- [运行方式](#运行方式)
- [规范符合性检查](#规范符合性检查)
- [架构与分层](#架构与分层)
- [核心业务流程](#核心业务流程)
- [项目文件结构](#项目文件结构)
- [逐文件代码说明](#逐文件代码说明)
- [设计模式](#设计模式)
- [GitHub API](#github-api)
- [测试清单](#测试清单)
- [交付物与仓库](#交付物与仓库)

---

## 功能概览

| Tab / 页面 | 功能 |
|---|---|
| **搜索** | 输入 GitHub 用户名搜索；展示用户卡片（头像、bio、统计）；三种错误 UI（404 / 403 / 断网）；支持重试 |
| **仓库列表** | 展示用户公开仓库；语言 + ⭐ + 相对更新时间；星标收藏/取消；下拉刷新；点行进详情 |
| **仓库详情** | 全名、描述、语言、⭐、Fork、更新时间；收藏切换；Safari 打开 GitHub 页面 |
| **收藏** | 已收藏仓库列表；左滑删除；空状态提示；与仓库列表/详情页星标同步 |

### 加分项

- **@Observable ViewModel**（iOS 17+）+ `ViewModelObserver` 桥接 UIKit 观察链
- **UserSearchCache** 用户搜索结果 5 分钟内存缓存，减少重复请求
- **ImageLoader** 基于 `NSCache` 的头像内存缓存
- **EmptyStateView** 统一加载中 / 空状态 UI
- **ErrorViewFactory** 按 `ServiceError` 差异化错误视图
- **暗色模式**：全局使用系统语义色（`.label` / `.secondarySystemBackground` 等）

---

## 功能截图

### 搜索用户（torvalds）
搜索成功后展示用户卡片：头像、bio、followers / following / public repos，以及「查看仓库」按钮。

![搜索用户](docs/screenshots/search-success.png)

### 仓库列表
展示仓库名、描述、主语言、⭐ 数与相对更新时间；右侧可收藏。

![仓库列表](docs/screenshots/repo-list.png)

### 仓库详情
展示 full_name、描述、语言、⭐、Fork、更新时间；支持收藏与在 Safari 打开。

![仓库详情](docs/screenshots/repo-detail.png)

### 收藏 Tab
已收藏仓库列表，显示语言、⭐ 与「来自 xxx」；支持左滑删除。

![收藏 Tab](docs/screenshots/favorites.png)

### 错误兜底
404：用户不存在时显示「用户 xxx 不存在」。

![404 用户不存在](docs/screenshots/error-404.png)

断网：网络错误的状态

![断网错误](docs/screenshots/error-network.png)

---

## 运行方式

1. 用 Xcode 15+ 打开 `GitHubSearch.xcodeproj`
2. 选择 iOS 模拟器（建议 iPhone 16 或更高，iOS 17+）
3. 点击 Run（⌘R）

> API 基址：`https://api.github.com`，无需 Token，未认证限流 **60 次/小时**。运行前请确保模拟器/设备有网络。

---

## 规范符合性检查

以下为对全部 Swift 源码的静态审查结果（截至当前版本）。

| 规范项 | 要求 | 检查结果 | 说明 |
|---|---|---|---|
| 语言 | Swift 5.10+ | ✅ 通过 | 使用 async/await |
| UI 框架 | UIKit 纯代码 | ✅ 通过 | 无 Storyboard（除 LaunchScreen）；无 SwiftUI |
| 布局 | NSLayoutConstraint / NSLayoutAnchor | ✅ 通过 | 全项目纯 Auto Layout |
| 第三方库 | 禁止 SnapKit / Alamofire 等 | ✅ 通过 | 无 SPM / CocoaPods 依赖 |
| 架构 | MVVM（VC + VM + Service） | ✅ 通过 | 见[架构与分层](#架构与分层) |
| 网络 | URLSession + async/await + Codable | ✅ 通过 | 仅在 `Services/` 中调用 |
| VC 禁止直接网络 | 不得调用 URLSession | ✅ 通过 | URLSession 仅出现在 Service 层 |
| ViewModel 纯净 | 不得 import UIKit | ✅ 通过 | 所有 ViewModel 仅 import Foundation / Observation |
| 持久化 | @UserDefault Property Wrapper | ✅ 通过 | `FavoritesStore` 使用 `@CodableUserDefault` |
| 错误处理 | enum ServiceError，禁止 try? | ✅ 通过 | 全项目无 `try?` |
| Optional | 禁止 `!` 强制解包 | ✅ 通过 | 使用 `guard let` / `if let` |
| 闭包 | escaping 使用 `[weak self]` | ✅ 通过 | VC / VM / Cell 异步闭包均已使用 |
| 文件规范 | 一个 class 一个文件，UpperCamelCase | ✅ 通过 | 26 个 Swift 文件各自独立 |
| 日志 | Logger（OSLog），禁止 print | ✅ 通过 | 无 `print` 调试输出 |
| 设计模式文档 | README 注明文件与行号 | ✅ 通过 | 见[设计模式](#设计模式) |

---

## 架构与分层

```mermaid
flowchart TB
    subgraph presentation [Presentation - UIKit]
        AppDelegate
        MainTabBarController
        SearchVC[SearchViewController]
        RepoListVC[RepoListViewController]
        RepoDetailVC[RepositoryDetailViewController]
        FavoritesVC[FavoritesViewController]
        Views[UserCardView / Cells / EmptyStateView / ErrorViewFactory]
    end

    subgraph viewmodel [ViewModel - Foundation + Observation]
        SearchVM[SearchViewModel]
        RepoListVM[RepoListViewModel]
        RepoDetailVM[RepositoryDetailViewModel]
        FavoritesVM[FavoritesViewModel]
        VMObserver[ViewModelObserver]
    end

    subgraph service [Service Layer]
        GitHubSvc[GitHubService]
        ImageLoader
        FavStore[FavoritesStore]
        SearchCache[UserSearchCache]
        MockSvc[MockGitHubService]
    end

    subgraph data [Data]
        Models[Models Codable]
        UserDefaults[(UserDefaults)]
        GitHubAPI[api.github.com]
    end

    SearchVC --> SearchVM
    RepoListVC --> RepoListVM
    RepoDetailVC --> RepoDetailVM
    FavoritesVC --> FavoritesVM
    SearchVC --> VMObserver
    RepoListVC --> VMObserver
    Views --> ImageLoader

    SearchVM --> GitHubSvc
    SearchVM --> SearchCache
    RepoListVM --> GitHubSvc
    RepoListVM --> FavStore
    RepoDetailVM --> FavStore
    FavoritesVM --> FavStore

    GitHubSvc --> GitHubAPI
    ImageLoader --> GitHubAPI
    FavStore --> UserDefaults
    GitHubSvc --> Models
```

**数据流向原则：**

- **ViewController**：创建 UI、通过 `ViewModelObserver` 绑定 ViewModel、渲染状态、处理用户交互
- **ViewModel**：持有 state（`@Observable`）、调用 Service、暴露 `ServiceError`，不接触 UIKit
- **Service**：网络请求、JSON 解析、UserDefaults 读写、`NotificationCenter` 通知

---

## 核心业务流程

### 1. App 启动流程

```mermaid
sequenceDiagram
    participant System
    participant AppDelegate
    participant TabBar as MainTabBarController
    participant SearchVC

    System->>AppDelegate: didFinishLaunching
    AppDelegate->>AppDelegate: 创建 UIWindow
    AppDelegate->>TabBar: rootViewController = MainTabBarController
    TabBar->>SearchVC: 嵌入 Search NavigationController
    SearchVC->>SearchVC: viewDidLoad → 显示搜索占位 UI
```

**步骤说明：**

1. `@main` 标记的 `AppDelegate` 作为入口（`AppDelegate.swift` 第 3 行）
2. `didFinishLaunching` 程序化创建 `UIWindow`，设置 `rootViewController = MainTabBarController()`（第 11–14 行）
3. `MainTabBarController` 初始化两个 Tab：搜索、收藏（`MainTabBarController.swift`）
4. `SearchViewController` 启动后显示搜索占位提示，等待用户输入

### 2. 搜索用户流程

```mermaid
sequenceDiagram
    participant User
    participant SearchVC as SearchViewController
    participant SearchVM as SearchViewModel
    participant Cache as UserSearchCache
    participant GitHubSvc as GitHubService
    participant API as GitHub API

    User->>SearchVC: 输入用户名 + 点击搜索
    SearchVC->>SearchVM: search(query:)
    SearchVM->>Cache: user(for:)
    alt 缓存命中（5 分钟内）
        Cache-->>SearchVM: GitHubUser
    else 缓存未命中
        SearchVM->>GitHubSvc: fetchUser(username:)
        GitHubSvc->>API: GET /users/{username}
        API-->>GitHubSvc: JSON
        GitHubSvc-->>SearchVM: GitHubUser
        SearchVM->>Cache: store(_:for:)
    end
    SearchVM->>SearchVC: ViewModelObserver onChange
    SearchVC->>SearchVC: render() → UserCardView
```

**错误分支**（`GitHubService.performRequest`）：

| HTTP / 网络状态 | ServiceError | 搜索页 UI |
|---|---|---|
| 404 | `.userNotFound` | 橙色卡片 +「用户不存在」 |
| 403 | `.rateLimited` | 红色卡片 +「API 限流」 |
| 断网 URLError | `.networkUnavailable` | 蓝色卡片 +「网络不可用」+ 重试按钮 |
| 其它 | `.invalidResponse` / `.decodingFailed` | 灰色卡片 + 重试按钮 |

### 3. 浏览仓库与收藏流程

```mermaid
sequenceDiagram
    participant User
    participant SearchVC
    participant RepoListVC
    participant RepoListVM
    participant FavStore as FavoritesStore
    participant UD as UserDefaults
    participant FavoritesVC

    User->>SearchVC: 点击「查看仓库」
    SearchVC->>RepoListVC: push RepoListViewController
    RepoListVC->>RepoListVM: loadRepositories()
    RepoListVM->>GitHubSvc: fetchRepositories(for:)
    User->>RepoListVC: 点击星标
    RepoListVC->>RepoListVM: toggleFavorite(_:)
    RepoListVM->>FavStore: toggle(_:)
    FavStore->>UD: @CodableUserDefault 写入
    FavStore->>FavoritesVC: Notification favoritesDidChange
    FavoritesVC->>FavoritesVC: reload 列表
```

**跨页面同步：** `RepoListViewController` 监听 `favoritesDidChange`，在收藏 Tab 删除后，仓库列表星标会自动刷新。

### 4. 仓库详情流程

用户在仓库列表点击某行 → `didSelectRowAt` → push `RepositoryDetailViewController`

- 展示全名、描述、语言、⭐、Fork、更新时间
- 点击收藏按钮 → `RepositoryDetailViewModel.toggleFavorite()` → `FavoritesStore`
- 点击「在 Safari 打开」→ `UIApplication.shared.open(htmlURL)`

---

## 项目文件结构

```
ios_app_ym/
├── .cursor/rules/project.mdc      # Cursor AI 编码规范
├── AI_WORKFLOW.md                 # AI 协作记录
├── README.md                      # 本文档
└── GitHubSearch/
    ├── AppDelegate.swift          # @main 入口，纯代码 Window 启动
    ├── ViewControllers/             # 5 个 ViewController
    ├── ViewModels/                # 4 个 @Observable ViewModel
    ├── Services/                  # 6 个 Service（含 Mock）
    ├── Models/                    # 2 个 Codable 模型
    ├── Views/                     # 4 个自定义 View / Cell / Factory
    └── Utilities/                 # Property Wrapper、观察桥接、日期格式化
```

---

## 逐文件代码说明

以下按模块说明各文件职责与关键逻辑。

### App 入口

**AppDelegate.swift**

| 行号 | 代码 | 说明 |
|---|---|---|
| 3 | `@main` | 标记应用入口 |
| 4 | `class AppDelegate` | 遵循 `UIApplicationDelegate` |
| 7–15 | `didFinishLaunching` | 创建 `UIWindow`，设置 `MainTabBarController` 为根控制器 |

**MainTabBarController.swift**

| 行号 | 说明 |
|---|---|
| 7–14 | 搜索 Tab：`SearchViewController` + 放大镜图标 |
| 16–23 | 收藏 Tab：`FavoritesViewController` + 星标图标 |
| 25 | `viewControllers = [...]` 注册两个 Tab |

### Models（数据模型，全部 Codable）

**GitHubUser.swift** — 用户模型：`login`、`name`、`avatarURL`、`bio`、`followers` / `following` / `publicRepos`；`displayName` 计算属性优先返回 `name`。

**GitHubRepository.swift** — 仓库模型：`id`、`name`、`fullName`、`repositoryDescription`、`htmlURL`、`language`、`stargazersCount`、`forksCount`、`updatedAt`、`ownerLogin`（从嵌套 `owner` 解码）。

### Utilities（工具与基础设施）

**ServiceError.swift**（第 3–50 行）

```swift
enum ServiceError: Error, Equatable {
    case userNotFound(username: String)  // HTTP 404
    case rateLimited                     // HTTP 403
    case networkUnavailable              // URLError 断网
    case invalidResponse                 // 非预期 HTTP 状态
    case decodingFailed(String)          // JSON 解析失败
}
```

Service 层统一抛出此枚举；ViewModel 捕获后交由 VC 渲染；`supportsRetry` 控制是否显示重试按钮。

**UserDefault.swift** — `@propertyWrapper struct UserDefault<T>` 与 `@CodableUserDefault<T: Codable>`：JSON 编解码读写 UserDefaults，解码失败返回默认值。

**ViewModelObserver.swift**（第 4–18 行）— 基于 `withObservationTracking` 递归注册 `@Observable` ViewModel 变化，供 UIKit ViewController 响应式刷新。

**DateFormatter+Relative.swift** — 仓库列表相对时间格式化（如「3 天前」）。

### Services（服务层）

**GitHubService.swift**

| 方法 | API Endpoint | 说明 |
|---|---|---|
| `fetchUser` | `GET /users/{username}` | 获取单个用户 Profile |
| `fetchRepositories` | `GET /users/{username}/repos` | 获取仓库列表，按更新时间排序 |
| `performRequest` | — | 发请求 → 检查 HTTP 状态码 → 返回 Data |

`performRequest` 逻辑（第 97–127 行）：`session.data(for:)` async 请求 → URLError 断网类映射 `.networkUnavailable` → 404→`.userNotFound`，403→`.rateLimited` → `do/catch` 解码，失败抛 `.decodingFailed`。

**ImageLoader.swift** — 从 URL 下载图片，`NSCache` 缓存最多 100 张，供 `UserCardView` 异步加载头像。

**FavoritesStore.swift**（第 7–45 行）— Singleton 收藏仓库；`@CodableUserDefault(key: "favorite_repositories")` 持久化；变更时 `post favoritesDidChange`。

**UserSearchCache.swift** — 内存缓存用户搜索结果，TTL 5 分钟，键名为小写 trim 后的用户名。

**MockGitHubService.swift** — 可注入的 Mock 实现，支持 `.success` / `.notFound` / `.rateLimited` / `.networkUnavailable` 场景，便于测试错误 UI。

**GitHubServiceProtocol.swift** — 协议抽象，ViewModel 通过依赖注入接入，便于测试替换。

### ViewModels（仅 Foundation + Observation，不 import UIKit）

| ViewModel | 职责 |
|---|---|
| `SearchViewModel` | `search(query:)` 查缓存或调 API；`retry()` 重试；`clearResults()` 清空 |
| `RepoListViewModel` | `loadRepositories()` 加载列表；`toggleFavorite(_:)` 切换收藏 |
| `RepositoryDetailViewModel` | `isFavorite` 查询状态；`toggleFavorite()` 切换收藏 |
| `FavoritesViewModel` | `reload()` 读取收藏；`remove(at:)` 按索引删除 |

所有异步 `Task` 使用 `[weak self]` 防止循环引用。

### ViewControllers（UIKit 表现层）

**SearchViewController.swift** — `UISearchBar` + `UserCardView` + 状态容器；`ViewModelObserver` 绑定；`renderStateContainer()` 切换 loading / 错误 / 占位；`openRepositories()` push 仓库列表。

**RepoListViewController.swift** — `UITableView` 展示仓库；`UIRefreshControl` 下拉刷新；监听 `favoritesDidChange` 同步星标；点行进详情。

**RepositoryDetailViewController.swift** — `UIScrollView` 可滚动详情页；收藏按钮 + Safari 打开按钮。

**FavoritesViewController.swift** — 空状态 `EmptyStateView`；左滑删除 `trailingSwipeActionsConfigurationForRowAt`；`viewWillAppear` 自动 reload。

### Views（自定义组件）

| 文件 | 说明 |
|---|---|
| `UserCardView` | 头像 + 名字 + @login + bio + 统计 +「查看仓库」按钮 |
| `RepositoryTableViewCell` | 仓库名 + 描述 + 语言/⭐/时间 + 收藏按钮 |
| `EmptyStateView` | 可复用空状态 / 加载中视图 |
| `ErrorViewFactory` | 按 `ServiceError` case 创建差异化错误卡片 |

---

## 设计模式

### 1. MVVM（Model-View-ViewModel）

- **ViewModel**：`SearchViewModel.swift` 第 4–81 行 — 持有 `@Observable` state，调用 `GitHubServiceProtocol`，不 import UIKit
- **View**：`SearchViewController.swift` 第 80–121 行 — `render()` 根据 ViewModel 状态切换 UI，`ErrorViewFactory` 负责错误视图

### 2. Singleton

- **文件**：`GitHubSearch/Services/FavoritesStore.swift:8`
- `FavoritesStore.shared` 持有全 App 唯一收藏列表，`NotificationCenter` 广播变化
- **为什么用**：任何页面收藏/取消收藏都操作同一份数据，UserDefaults 写入集中管理

### 3. Factory

- **文件**：`GitHubSearch/Views/ErrorViewFactory.swift:3`
- `makeView(for:onRetry:)` 根据 `ServiceError` case 创建差异化错误视图（图标、颜色、重试按钮）
- **为什么用**：避免 ViewController 里堆叠 if-else

### 4. 依赖注入（Protocol）

- `GitHubServiceProtocol` — ViewModel `init` 接受协议类型，默认注入 `GitHubService.shared`
- `MockGitHubService` 可在测试或演示时替换真实网络层

---

## GitHub API

| 用途 | Method | Endpoint |
|---|---|---|
| 用户 Profile | GET | `/users/{username}` |
| 用户仓库 | GET | `/users/{username}/repos?sort=updated&per_page=30` |

请求头：`Accept: application/vnd.github+json`，`User-Agent: ios-github-search/1.0`。

---

## 测试清单

| 场景 | 操作 | 预期 |
|---|---|---|
| 正常搜索 | 搜索 `octocat` | 显示用户卡片，可进入仓库列表 |
| 404 | 搜索不存在用户名 | 显示「用户不存在」专属 UI |
| 403 | 短时间频繁搜索 | 显示限流提示 |
| 断网 | 关闭网络后搜索 | 显示网络错误 UI + 重试按钮 |
| 缓存 | 5 分钟内重复搜索同一用户 | 即时显示，无 loading |
| 收藏 | 仓库页点星标 | 收藏 Tab 出现该仓库 |
| 取消收藏 | 收藏 Tab 左滑删除 | 仓库页星标变灰 |
| 持久化 | 收藏后杀进程重启 | 收藏仍在 |
| 下拉刷新 | 仓库列表下拉 | 重新加载最新数据 |
| 详情页 | 点击仓库行 | 显示详情，可收藏 / Safari 打开 |
| 布局 | Console 检查 | 无 Auto Layout 冲突警告 |

### 测试错误状态（Mock 注入）

项目内置 `MockGitHubService`，可在 `SearchViewController` 初始化时注入：

```swift
let mock = MockGitHubService()
mock.scenario = .rateLimited
SearchViewController(viewModel: SearchViewModel(service: mock))
```

可选 scenario：`.success` / `.notFound` / `.rateLimited` / `.networkUnavailable`

---

## 交付物与仓库

| 交付物 | 路径 |
|---|---|
| 源码 | `GitHubSearch/` |
| Cursor 规范 | `.cursor/rules/project.mdc` |
| AI 协作记录 | `AI_WORKFLOW.md` |
| 截图 | 需自行补充到 README |
| 录屏 | 需自行录制 |
| 远程仓库 | 需自行 push |
