# W1–W2 实操与避坑：架构底座、授权体系与本地回环安全

> [← 返回主线蓝图 DIRECTION.md](../DIRECTION.md) · [文档地图](../README.md#文档地图主线--4-个专题子页--2-个栈无关契约) · [验收总表](./04-pitfalls-and-checklists.md)

本页解决本地归因工作台最容易踩爆的前置工程地基：**Local-First 架构与多站隔离**、**Google 官方 API 免绑卡三档授权**、**网络代理与 `doctor` 自检**，以及**本地回环服务安全与 Windows 远程拉日志防坑**。

---

## W1 · 架构底座、配置驱动与多站隔离

### 1. Local-First 与两层解耦原则
- **全本地部署 · 数据零外传 + 栈无关契约**：推荐单进程轻量全栈（任意前后端栈均可，如 Node/TypeScript、Python FastAPI 或 Go + 轻量 Web 控制台 + **本地 SQLite**），所有凭据、历史搜索词与清洗后的聚合指标全部保存在本机，不设第三方中心采集库，严禁落盘客户 PII 原文或裸访客 IP。为防止 AI 从纯文档施工时暗中漂移口径，随仓附带与技术栈无关的 **[`schema/sqlite-v1.sql`](../schema/sqlite-v1.sql)**（含时区表名后缀与 `data_state` 成熟度字段）与 **[`tests/golden-fixtures.json`](../tests/golden-fixtures.json)**（8 组核心边界断言）。
- **4 天滚动回补与跨时区表隔离**：因 GSC `final` 延迟 2–3 天、GA4 标准报表延迟 24–48h（跨产品联动可达 72h），每张事实表须带 `data_state`（`'preliminary' | 'settled'`）与 `synced_at_utc`，每日同步默认回溯重拉过去 **4 天**执行幂等 `UPSERT`，严禁把“昨天”落库后不再更新；GSC（`gsc_daily_pt`，PT 时区）与 GA4（`ga4_daily_prop`，站点时区）分表存储，严禁在单日粒度直接跨源相除。
- **核心必选层与扩展适配器解耦**：
  - **核心必选层**：只依赖 **Google Analytics Admin/Data API + Google Search Console API**，任何已装 GA4 与 GSC 的网站均可零改造接入；
  - **外置配置驱动（如 `events.config.json`）**：将主转化事件（如询盘提交 / 下单成交 / 注册试用 / 预约 / 订阅）、直连互动（邮箱 / IM / 电话）、辅助社媒互动、非目标分流与微转化漏斗步骤全部放进外部配置文件，禁止在代码里写死单一行业的事件名；
  - **可选扩展适配器（Plugin Adapters）**：按站点基础设施按需插拔——后端脱敏业务/订单与 `/healthz` 通知引擎健康汇总、源站 Nginx/Caddy 访问日志只读解析、CDN 边缘分析/WAF/RUM、Bing Webmaster / 广告消耗数据。

### 2. 多站点隔离与零追踪站点兼容（高频暗坑）
当一套工作台同时看多个域名（例如主业务站 + 零追踪合规展示站/品牌核验静态站）时，必须落实三条隔离铁律：

1. **各站独立统计起始日**：
   - 多站总览视图汇总 GSC/GA4 数据时，**严禁复用当前选中站的上线起始日**去截断其他站点（否则切换站点时总览里同一行数字会莫名跳变）；必须按各站配置文件中的独立 `startDate` 起算，并在界面上显式标明每站的起算日。
2. **本地 SQLite 快照按站点分区保留**：
   - 清理历史同步快照或缓存表时，必须按 `site_id` / `zone_label` **分组保留最新 N 条**；严禁使用全局 `ORDER BY created_at DESC LIMIT 30`（主站高频同步很快会把低频副站的唯一有效快照顶掉）。
3. **零追踪站点防 `NaN` 静默崩溃**：
   - 对于刻意不装 GA4、无 VPS 日志、无 RUM 的零追踪静态站，所有跨源汇总数值（例如边缘 `uniques` 与页面浏览数）必须显式做**有限非负整数兜底**，防止类似 `Math.min(undefined, pageViews)` 产生 `NaN`（JSON 序列化变 `null`，或 AI 简报直接输出 `约 NaN 位访客`）；
   - AI 简报与面板模块按站点能力开关（如 `ga4Enabled` / `vpsEnabled` / `backendEnabled`）条件输出，不硬凑空指标。

---

## W2 · 授权体系、网络代理与本地回环安全

### 1. 为什么不能写“无头浏览器自动点网页配 Google Cloud”？
1. **登录墙与风控拦截**：Google 登录受密码、手机 2FA、Passkey 与人机校验保护，自动化脚本强登极易触发风控，并带来主账号凭据泄露风险；
2. **控制台 UI 改版频繁**：Google Cloud（如原 OAuth 同意屏幕已迁入 `Google Auth Platform`）与 GA4 后台菜单经常调整，写死网页点击路径极易失效；
3. **官方已提供静默 CLI**：建项目与启用 API 只需几条标准 `gcloud` 命令即可稳定完成。

### 2. `gcloud` CLI 的真实能力边界
- **可 100% 静默完成（替代约 80% 网页点选操作）**：
  ```bash
  gcloud auth login
  gcloud projects create my-analytics-dash --name="Search-to-Lead Workbench"
  gcloud config set project my-analytics-dash
  gcloud services enable analyticsadmin.googleapis.com analyticsdata.googleapis.com searchconsole.googleapis.com
  ```
  *(服务账号模式下)* 可直接用 `gcloud iam service-accounts` 在终端创建服务账号并导出 JSON 密钥，完全跳过网页 OAuth 同意屏幕。
- **做不到的两条硬红线（Google 政策限制，勿硬撞）**：
  1. 旧命令 `gcloud alpha iap oauth-clients` 仅专供 IAP 且后端接口已下线，无法纯靠 `gcloud` 创建通用 `Desktop app` / `Web` OAuth 客户端与同意屏幕；
  2. `gcloud` 默认公共客户端 ID 被限制请求 `analytics.readonly` / `webmasters.readonly` 等分析范围，必须通过 `--client-id-file=client_secret.json` 传入自己的客户端或使用已过审应用。

### 3. 三档渐进式授权体系（按技术背景任选其一）

| 档位 | 适用人群 | 是否需要进 Google Cloud 网页 | 实现路径 |
|---|---|---|---|
| **A 档 · 一键授权（产品化形态）** | 面向非技术用户的公开桌面/托管工具 | **零配置** | 以正式官网、隐私条款与简短演示录屏通过 Google OAuth 验证。**`analytics.readonly` + `webmasters.readonly` 属 Sensitive Scope（非 Restricted），免昂贵 CASA 第三方安全审计，免费可过审**。过审后用户点一次 “Sign in with Google” 即可授权，Token 仅存本机。*(需要自动修改 Key Events 时再将 `analytics.edit` 拆为可选管理员模式。)* |
| **B 档 · 纯命令静默服务账号（自用定时首选）** | 自托管开发者 / 无人值守定时任务 | **不碰网页 OAuth，只跑 CLI** | `gcloud` 静默建项 + 开 3 个 API + `gcloud iam service-accounts` 生成 JSON 密钥（RS256 零依赖签名即可换 Access Token）；将 `bot@<PROJECT_ID>.iam.gserviceaccount.com` 添入 GA4（查看者）和 GSC（只读用户）即可，彻底告别 7 天重登、浏览器回跳与 Token 数量上限（小代价：GA4 审计日志统一记录机器人邮箱）。 |
| **C 档 · `gcloud` + Desktop JSON + AI 伴飞** | 习惯“一处登录读名下全部站点”的自建站长 | **`gcloud` 开 API + 网页点 1 次下 JSON** | `gcloud` 建项开 API 后精准打开创建 `Desktop app` 客户端页面（原生支持 `http://127.0.0.1:<port>/oauth2callback` 任意空闲端口，**勿误选 Web 应用**）；**人在正常浏览器过登录和 2FA，AI 接管本地 JSON 解析、授权回调与资源匹配**。*(新建自用项目在 `Google Auth Platform` 中也可留意 `Personal` 类型选项，已有 `External` 应用不可转换。)* |

> **关键提醒 1（免外币信用卡）**：`searchconsole.googleapis.com`、`analyticsadmin.googleapis.com`、`analyticsdata.googleapis.com` 在标准配额内**100% 免费**，建项目、开 API、建 OAuth 客户端或服务账号**均不需要绑定 Billing Account（信用卡）**（仅超额提额或混用 BigQuery/Cloud VM 等付费云服务时才需绑卡）。
>
> **关键提醒 2（摆脱 OAuth 7 天强制过期）**：采用 C 档 Desktop OAuth 时，若 GCP OAuth Audience 长期停留在 **`Testing`** 模式，Refresh Token 会被 Google 强制 **7 天失效**！自用工作台可直接切换至 **`Production`**（以未验证状态自用，限 100 用户、首次需在警告页点 `Advanced` 放行，且**切换后须重新授权一次**刷新 Token），或直接改用 B 档服务账号彻底消除每周重登烦恼。
>
> **关键提醒 3（避免 `403 ACCESS_TOKEN_SCOPE_INSUFFICIENT`）**：若既要自动同步 Key Events 又要拉标准/实时报表，必须同时启用 Admin API + Data API，并在同一套凭据中同时申请 `analytics.edit` 与 `analytics.readonly`。

### 4. 第 0 步网络代理分流与开机 `doctor` 自检
1. **最容易卡死的 3 个网络坑**：
   - 需稳定访问 `console.cloud.google.com`、`accounts.google.com`、`analytics.google.com`、`search.google.com/search-console` 与 `googleapis.com`；
   - **浏览器通 ≠ 终端程序通**：本地 Node / Python / `gcloud` 常不自动继承浏览器代理，工作台应支持显式配置代理地址（自动注入 `HTTP_PROXY` / `HTTPS_PROXY`），或引导开启代理客户端的 **TUN 虚拟网卡模式**；
   - **本机环回回调必须免代理绕过（Bypass）**：桌面 OAuth 回跳 `http://127.0.0.1:<port>/oauth2callback` 时，代理软件必须把 **`127.0.0.1` 与 `localhost`** 加入直连绕过列表。
2. **开机 `doctor` 自检器必检项**：
   - ① 检测 3 个官方 API 域名的 TLS 连通性与代理配置是否真实生效；
   - ② 检测 `127.0.0.1` 回调端口（遇 `EADDRINUSE` 自动切换系统空闲端口 `0`）、绕过状态与旧标签过期 `state` 容错；
   - ③ 检测 3 个 API 启用状态、Token Scope 完整度、GA4 配额余量（请求传入 `returnPropertyQuota: true` 并写入 `sync_runs.quota_remaining`——注意标准免费版单 GCP 项目**每个媒体资源（per property）**上限约 **14,000 Core Tokens/小时**，未来接 AI 对话查数易撞顶），并通过 `accountSummaries → dataStreams` 按规范域名 / `G-XXXX` 精确匹配目标媒体资源（杜绝串拉到同账号下其他站点）。
   - ④ **Cloudflare Free GraphQL 套餐边界与防截断校验**：`firewallEventsAdaptiveGroups` **仅限 Pro+ 套餐**，Free 套餐调用会直接报权限错；Free 适配器须改用 `firewallEventsAdaptive`（原始安全事件，保留 ≥31 天，本地聚合）、`httpRequests1dGroups` 与 `httpRequestsAdaptiveGroups`。查询 `rumPageloadEventsAdaptiveGroups` 时尽量切为 **≤4–7 天短窗**并同时拉取 `avg { sampleInterval }`，遇 `sampleInterval > 1` 须拆短窗或标明采样；任何外部 API/MCP 导入前强制断言 `sum(responseStatusMap.requests) === sum.requests` 且无截断标记，防止残缺响应覆盖本地历史。

### 5. 本地回环服务的隐蔽安全基线与 Windows 远程拉日志防坑
不要以为“只绑定了 `127.0.0.1`”就万事大吉——本机浏览器里的任意外部网页仍可能尝试 DNS Rebinding 或跨站 `POST` 攻击本地端口：

1. **HTTP 回环入口纵深防护**：
   - **强制回环监听 + `Host` 白名单**：只监听 `127.0.0.1` / `::1`，服务端强校验请求头 `Host` 仅允许 `127.0.0.1:<port>`、`localhost:<port>`、`[::1]:<port>`（阻断 DNS Rebinding）；
   - **写接口防跨站请求伪造**：所有 `POST`/`PUT`/`DELETE` 强校验回环 `Origin`（或拒绝非回环来源）+ 自定义请求头（如 `X-Workbench-CSRF: 1`）；
   - **响应安全头**：统一加严格 `Content-Security-Policy`（如 `default-src 'self'; script-src 'self'; form-action 'none'`）与 `Cache-Control: no-store`；
   - **JSON 输入与客户端上限**：导入/配置接口正确处理合法 JSON `null` 或非对象输入（返回 `400` 而非抛 `500`）；所有出站 HTTPS 客户端设置最大响应体积上限（如 `25 MB`）与超时保护。
2. **OAuth `state` 与 `.env` 原子写入铁律**：
   - **`state` 仅纯内存持有，且在 `?error=` 分支之前强校验**：若把 `OAUTH_STATE` 写进 `.env.local`，异常退出会残留死键；若只在 `?code=` 分支校验 `state` 而不校验 `?error=`，外部网页可用 `<img src="http://127.0.0.1:<port>/oauth2callback?error=access_denied">` 静默中止你的本地授权流程；
   - **`.env` 安全写回**：通过 UI 保存配置回写 `.env.local` 时，严格拒绝包含 `\r` / `\n` 的值（防环境变量注入），并先写入同目录临时文件、锁权限 `0600` 后再原子 `rename` 替换。
3. **Windows 远程 `ssh` 拉源站日志两大工程坑**：
   - **防 `spawn ENAMETOOLONG`**：Windows 命令行长度上限远低于 Linux，把长段 Python/Shell 解析脚本 Base64 拼进 `ssh` 参数极易直接崩溃；正确做法是将脚本通过 **`ssh ... -- <host> 'python3 - <args>'`** 经 `stdin` 管道直传，并配套 stdout 体积上限（如 `10 MB`）与执行超时（如 `30s`）；
   - **防 SSH 选项注入**：所有 `sshHost` / 远端路径参数必须做严格白名单校验（禁止以 `-` 开头），且在主机名前强制加上 `--` 终止选项解析，杜绝 `-oProxyCommand=...` 注入风险；
   - **GDPR / *Breyer* 动态 IP 跨境合规铁律**：欧盟法院认定访问日志动态 IP 属于个人数据，若把裸日志拉回境外个人电脑再清洗会触发跨境传输义务。**24h 轮换随机盐哈希、离线免费 ASN 查表（如 `GeoLite2-ASN` / `IPtoASN`）与 6 级行为聚合必须 100% 在远端 VPS 内存中完成**，经 SSH `stdout` 回传本机的只能是彻底脱敏的聚合计数 JSON，源站 `logrotate` 建议仅保留 7–14 天。

---

> 下一步：[W3–W4A：核心 9 大分析模块与防失真统计口径 →](./02-modules-and-metric-accuracy.md) · [返回主线 DIRECTION.md](../DIRECTION.md)
