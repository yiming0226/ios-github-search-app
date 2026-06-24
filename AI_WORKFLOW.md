# AI Workflow — GitHub Search iOS App

本文档记录使用 Cursor 完成 iOS 作业的真实协作过程。

---

## Prompt 示例 1：创建 GitHubService

**Prompt：**

```
按照 MVVM 规范创建 GitHubService，使用 URLSession + async/await + Codable。
实现 fetchUser(username:) 调用 GET /users/{username}，
fetchRepositories(for:) 调用 GET /users/{username}/repos?sort=updated&per_page=30。
Service 层定义 ServiceError 枚举，处理 404（userNotFound）、403（rateLimited）、断网。
请求头加 Accept: application/vnd.github+json。
禁止 try? 和 Alamofire。遵守 .cursor/rules/project.mdc。
```

**AI 输出要点：**

- 生成 `GitHubSearch/Services/GitHubService.swift`，基址 `https://api.github.com`
- `performRequest` 统一处理 HTTP 状态码，`do/catch` 向上抛 `ServiceError`
- `makeRequest` 设置 `Accept` 和 `User-Agent`

**手动修改：**

- `JSONDecoder` 增加 `dateDecodingStrategy` 自定义 ISO8601（兼容 GitHub 带小数秒的 `updated_at`）
- 404 改为 `ServiceError.userNotFound(username:)`，文案可显示「用户 xxx 不存在」
- 去掉 `keyDecodingStrategy = .convertFromSnakeCase`（与 `GitHubUser` 手写 `CodingKeys` 冲突，见 Bug 修复 1）

---

## Prompt 示例 2：搜索页用户卡片 MVVM

**Prompt：**

```
按作业要求重做 SearchViewController + SearchViewModel：
- 输入用户名，点搜索按钮或失焦时调用 fetchUser
- 加载中显示指示器，成功显示 UserCardView（头像、bio、followers/following/public_repos）
- 「查看仓库」按钮 push 到 RepoListViewController
- ViewModel 用 @Observable（iOS 17+），禁止 import UIKit
- ViewController 不直接调 URLSession
```

**AI 输出要点：**

- `SearchViewModel` 暴露 `user` / `isLoading` / `error` / `lastQuery`
- `UserCardView` 纯代码 NSLayoutConstraint 布局用户卡片
- `ViewModelObserver` 用 `withObservationTracking` 桥接 UIKit 刷新

**手动修改：**

- 头像加载抽到 `ImageLoader`（`NSCache` 缓存），`UserCardView` 调用 `ImageLoader.shared`
- 加分项：`UserSearchCache` 同名用户 5 分钟内直接返回缓存，减少 API 调用
- 删除旧版关键词搜索（`/search/users`）和 `UserTableViewCell`，对齐作业「按用户名查资料」流程

---

## Prompt 示例 3：三种错误态 + 空状态 UI

**Prompt：**

```
搜索页和仓库列表页为 ServiceError 分别显示不同图标和文案：
404 用户不存在、403 限流、断网，其它错误带重试按钮。
用 ErrorViewFactory 工厂创建错误视图，EmptyStateView 统一加载中/空状态。
404 用 person.crop.circle.badge.questionmark，403 用 hourglass，断网用 wifi.slash。
```

**AI 输出要点：**

- `ErrorViewFactory.makeView(for:onRetry:)` 根据 `ServiceError` case 返回不同背景色 + SF Symbol
- `EmptyStateView.loading()` / `make(...)` 用于加载中和初始占位
- `ServiceError.localizedMessage` 返回作业指定文案（如「GitHub API 限流，1 小时后再试」）

**手动修改：**

- `supportsRetry` 控制 404/403 不显示重试，网络/解析错误才显示「重试」
- 仓库列表 `RepoListViewController` 下拉刷新用 `UIRefreshControl`，错误态同样复用 `ErrorViewFactory`

---

## Bug 修复记录

### Bug 1：搜索用户后显示「数据解析失败」

**现象：**

模拟器搜索 `yiming0226`，HTTP 200 但 UI 显示「请求失败 / 数据解析失败，请稍后重试」。

**Prompt：**

```
搜索 yiming0226 返回 200 但 decode 失败，ErrorViewFactory 显示数据解析失败。
curl 能拿到正常 JSON，检查 GitHubUser CodingKeys 和 JSONDecoder 配置。
```

**原因：**

`JSONDecoder` 同时开启 `convertFromSnakeCase`，`GitHubUser` 的 `CodingKeys` 又写了 `avatar_url` 等原始键名，键名双重转换导致匹配失败。

**修复：**

```diff
 // GitHubService.swift
 self.decoder = JSONDecoder()
-self.decoder.keyDecodingStrategy = .convertFromSnakeCase
 self.decoder.dateDecodingStrategy = .custom(Self.decodeDate)
```

保留 `GitHubUser` / `GitHubRepository` 手写 `CodingKeys`，不再叠加 snake_case 策略。

---

### Bug 2：ViewModelObserver 编译失败

**现象：**

```
ViewModelObserver.swift: Escaping closure captures non-escaping parameter 'access'
```

**Prompt：**

```
ViewModelObserver observe 方法编译报错，
onChange 闭包里递归调用 observe 时捕获了 access 参数，怎么修？
```

**修复：**

```diff
 static func observe<O: Observable>(
     _ viewModel: O,
-    access: (O) -> Void,
+    access: @escaping (O) -> Void,
     onChange: @escaping () -> Void
 )
```

`access` 会在 `withObservationTracking` 的逃逸 `onChange` 里被递归使用，必须标记 `@escaping`。

---

## 拒绝 AI 建议的记录

**场景：**

AI 建议使用 SnapKit 简化 Auto Layout，并引入 Alamofire + Kingfisher 处理网络和图片。

**拒绝原因：**

- 作业规范明确禁止 SnapKit，必须使用 `NSLayoutConstraint` / `NSLayoutAnchor` 纯代码布局
- 禁止第三方网络库（Alamofire）和图片库（Kingfisher）
- `.cursor/rules/project.mdc` 已写明约束

**最终方案：**

- 布局全部用 `NSLayoutConstraint.activate([...])`，如 `SearchViewController` 里 `searchBar` 四边约束
- 网络走 `GitHubService` + `URLSession`
- 头像走自写 `ImageLoader`（`NSCache` + `URLSession`），放在 `Services/ImageLoader.swift`

---

## Cursor Rules

项目规范见 `.cursor/rules/project.mdc`，主要约束：

| 类别 | 规则 |
|------|------|
| 架构 | MVVM：ViewController + ViewModel + Service |
| 网络 | URLSession + async/await + Codable；VC 禁止直接调 URLSession |
| ViewModel | 禁止 `import UIKit` |
| UI | UIKit 纯代码 Auto Layout；禁止 SwiftUI / SnapKit |
| 错误 | `ServiceError` 枚举；禁止 `try?` 吞异常 |
| 持久化 | UserDefaults + `@CodableUserDefault` |
| 内存 | 逃逸闭包必须 `[weak self]` |
| 禁止项 | 第三方库、`!` 强解包、`print` 调试 |

完整内容见仓库内 `.cursor/rules/project.mdc`。
