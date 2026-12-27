# Search-to-Lead 工作台专版蓝图 · 主线总览（`DIRECTION.md`）

> **定位声明**：这是一份**彻底脱敏、去行业化、与前后端框架解耦的 Local-First 本地归因与流量巡检工作台蓝图**。它专为**已有运行中网站**的团队打造，剥离整站建站步骤，只聚焦如何用 Google 官方免费 API、本地 SQLite 与可选边缘/源站数据源，搭出一套**口径准确、本地安全、可长期沉淀历史**的决策工作台。
>
> **阅读方式**：先用 5 分钟通读本页理清架构边界与 W1–W6 决策红线，再按当前阶段进入 [`docs/`](./docs/) 对应的 4 个专题子页落地验收。*如需完整建站、信任合规、表单邮件与隐私横幅方案，请移步全链路姐妹仓 [**loneryqt/search-to-lead**](https://github.com/loneryqt/search-to-lead)。*

---

## 零、为什么给工作台单独出蓝图，而不提供“框架模板代码”？

1. **运行环境与技术栈各异**：有人偏爱单文件 Node/TypeScript + SQLite，有人习惯 Python FastAPI / Go / Rust + Vue/React，也有人需要对接不同云厂商或自建反代日志格式；
2. **数据源组合差异极大**：极简站只接 GA4 + GSC，进阶站会叠加 CDN 边缘分析/WAF、VPS Nginx 日志、后端脱敏业务汇总或零追踪副站；
3. **重型模板维护脆弱，核心价值在口径与防坑**：真正决定工作台能否长期可信的，不是 UI 组件库，而是**授权边界、本地回环安全、防失真统计口径、高阶爬虫清洗与跨平台可视化细节**——把这些稀缺经验固化成蓝图交给 AI，就能为你的真实站点一次生成最贴合的代码。

---

## 一、如何交给 AI 落地（3 步启动 + 按场景裁剪）

### 1. 启动步骤
1. 将本仓库（`DIRECTION.md` 与 `docs/`）放入你的工作台项目上下文；
2. 发送下方纯工作台启动指令，回答 AI 关于你站点、数据源与环境的 6 个问题；
3. **坚持分阶段验收**：先跑通 **Phase 1（GA4 + GSC + SQLite + 三层洁净开关 + `doctor` 自检）**，再按需接入后端对账、源站日志或边缘 WAF 适配器。

### 2. 可直接复制的纯工作台 AI 启动指令

```text
请先通读本仓库主线文档《DIRECTION.md》，先不要一次性读取全部子页。本轮只构建“本地归因与流量巡检工作台”，不需要修改我的网站前端建站架构。

第一步：用简洁问题向我确认以下 6 项背景：
1. 我的商业模式与核心转化事件（B2B 询盘 / DTC 电商成交 / SaaS 注册试用 / 服务预约 / 内容订阅，以及当前 GA4 里已有的事件名）；
2. 我计划接入的数据源组合（必选：GA4 + GSC；可选：CDN 边缘分析/WAF、VPS 源站访问日志、后端脱敏业务汇总、Bing Webmaster）；
3. 站点数量与特殊形态（单站还是多站？是否包含不装 GA4 的零追踪合规/展示静态站？）；
4. 我偏好的 Google 授权方式（B 档：gcloud 静默服务账号 / C 档：gcloud + Desktop OAuth JSON / A 档：面向多用户的已过审 OAuth）；
5. 运行环境与偏好技术栈（Windows / macOS / Linux，是否需要配置代理或 TUN 绕过 `127.0.0.1`，偏好 Node / Python / Go + 何种轻量前端）；
6. 站点当前流量阶段与本轮最想先落地的 MVP 模块（上线 <30 天冷启动期日均数位～十余位真人，还是成熟期月访客 ≥1,000？冷启动期优先上线实时验真、GSC 机器人点击预警与第一方线索归因，延后漏斗与 AI 周报）。

第二步：结合我的回答，输出「Phase 0–1 冷启动 MVP 必做」「Phase 2–3 进阶模块」「当前跳过」三档计划，并明确区分：
- 哪些由你（AI）按对应 docs/ 子页细则自主实现并验收；
- 哪些涉及账号登录、2FA、GCP 控制台操作、授权服务账号权限或配置生产只读密钥，必须由我亲自确认执行。

第三步：方案确认后，只加载本轮阶段对应的 docs/ 专题子页与《docs/04-pitfalls-and-checklists.md》，严格遵守防失真口径、本地回环安全与零 PII 红线，每完成一个阶段给出可复现的验证证据。
```

### 3. 按站点现状快速裁剪

| 你的站点现状 | 优先落地范围 | 可跳过或延后的适配器 |
|---|---|---|
| **托管 SaaS / 静态站（Shopify / WordPress / Vercel / CF Pages）** | `W1` Local-First 底座、`W2` 三档授权 + `doctor`、`W3` 模块 ①–⑤ + ⑧–⑨、`W4A` 三层洁净与统计口径、`W5` 控制台可视化 | 自建 VPS SSH 日志拉取（改用可选 CDN 边缘适配器） |
| **自建 VPS + 反代 + CDN 站长 / 工程团队** | `W1–W6` 全量（含源站 6 级行为日志清洗、跨层去重合成、边缘反爬协同与后端脱敏对账） | 无（按业务配 `events.config.json` 即可） |
| **多站点矩阵（主业务站 + 零追踪合规/品牌静态站）** | 必读 `W1` 多站独立起算基线、按站分区 SQLite 快照与零追踪站兜底策略 | 副站跳过 GA4/后端适配器 |
| **已有简单看板，但发现数据失真 / 每周掉登录 / 图表误导** | 直奔 `W2`（OAuth `Production` + 回环安全）、`W4A`（8 条防失真口径）、`W4B`（日志防误杀）与 `W5`（`monotoneX` + 并发守卫） | 无需推翻重做整套工程 |

---

## 二、工作台数据流与分层架构

```mermaid
flowchart LR
    subgraph Sources["外部只读数据源（核心必选 + 可选扩展）"]
        GSC["GSC Search Analytics API（必选）"]
        GA4["GA4 Admin / Data API（必选）"]
        CDN["CDN 边缘 / WAF / RUM（可选）"]
        VPS["源站访问日志只读流（可选）"]
        BE["后端脱敏计数 & /healthz（可选）"]
    end

    subgraph Local["本地工作台（Local-First · 仅回环监听）"]
        CFG["外置配置 events.config.json & 多站基线"]
        DOC["doctor 自检 + 代理/授权/回环安全层"]
        HYG["清洗与口径引擎：三层洁净 · 跨层去重 · 盐哈希 · 时区对齐"]
        DB["本地 SQLite 增量历史库（按站点分区 · 零 PII）"]
        UI["控制台可视化（①–⑨ 模块 · Small Multiples · AI 简报导出）"]
    end

    GSC --> DOC
    GA4 --> DOC
    CDN --> DOC
    VPS --> DOC
    BE --> DOC
    CFG --> HYG
    DOC --> HYG
    HYG --> DB
    DB --> UI
```

> **核心原则**：所有 OAuth / Service Account 凭据、历史搜索词表与清洗后的聚合指标**只保存在你本机**；任何层都**不落盘原始客户 PII 或裸访客 IP**。

---

## 三、W1–W6 主线决策概览

下面每个模块只保留 **核心目标 + 主线动作 + 致命红线 + 子页入口**；具体参数、反例与校验步骤全部沉淀在 [`docs/`](./docs/)。

### W1 · 架构底座、配置驱动与多站隔离
- **核心目标**：做到数据零外传、跨行业配置复用、永久沉淀历史同比，并让多站点与零追踪站点和平共处。
- **主线动作**：
  1. 单进程轻量全栈 + **本地 SQLite 增量历史库**（随仓附栈无关 [`schema/sqlite-v1.sql`](./schema/sqlite-v1.sql) 与 [`tests/golden-fixtures.json`](./tests/golden-fixtures.json)，含 `data_state` 成熟度字段与 **4 天滚动回补**）；
  2. 核心必选层（GA4 + GSC）与可选扩展适配器（后端对账 / 源站日志 / CDN / Bing）解耦，所有转化与漏斗事件外置在 `events.config.json`；
  3. 多站点各自维护独立统计起始日与按站点分区的快照清理策略；零追踪站点显式做有限非负整数兜底并按开关条件生成 AI 简报。
- **致命红线**：严禁上传用户凭据或全站数据到第三方中心库；严禁在数据库落盘客户 PII 原文；严禁用全局 `LIMIT` 裁切缓存快照顶掉低频副站，或让缺失数据源静默产出 `NaN`。
- **详看细则**：[`docs/01-auth-network-and-local-security.md#w1`](./docs/01-auth-network-and-local-security.md#w1--架构底座配置驱动与多站隔离)

### W2 · 授权体系、网络代理与本地回环安全
- **核心目标**：免绑外币信用卡稳定跑通 Google 官方 API，告别 7 天掉登录与代理卡死，同时补齐本地回环服务的安全防线。
- **主线动作**：
  1. 放弃脆弱的无头浏览器点网页配置，基于 `gcloud` 真实能力边界在 **A 档（一键过审 OAuth）/ B 档（纯 CLI 服务账号）/ C 档（`gcloud` + Desktop JSON + AI 伴飞）** 中任选其一；
  2. 自用工作台优先选 **B 档服务账号**，或将 GCP OAuth Audience 切为 `Production` 摆脱 7 天强制过期；内置 **`doctor` 开机自检**（含 GA4 `returnPropertyQuota` 14,000/h 余量与 Cloudflare Free GraphQL 套餐边界）；
  3. 落实回环纵深安全（校验回环 `Host` / `Origin` + CSRF 头 + 严格 `CSP` + `no-store`、`state` 纯内存且先于 `?error=` 校验、`.env` 原子 `0600` 写回、HTTP 客户端响应体上限），Windows 远程拉日志走 `ssh ... -- <host>` 的 `stdin` 管道（**GDPR：盐哈希、ASN 查表与聚合 100% 在 VPS 内存完成**）。
- **致命红线**：严禁写无头浏览器自动登录 Google；严禁在 `?error=` 分支跳过 `state` 校验或向 `.env` 写入未过滤换行符；严禁在 Windows 把长脚本 Base64 拼进 `ssh` 命令行参数或省略 `--` 防选项注入。
- **详看细则**：[`docs/01-auth-network-and-local-security.md#w2`](./docs/01-auth-network-and-local-security.md#w2--授权体系网络代理与本地回环安全)

### W3 · 核心 9 大分析模块与跨源合表
- **核心目标**：在一套简洁面板里串起“搜索词曝光 → 着陆页转化 → 第一方线索溯源 → AI 参谋周报”的完整归因闭环。
- **主线动作**：
  1. 先跑通核心基石（冷启动期聚焦 ①③ + ⑥ 升级版第一方线索桥）：① 30 分钟实时验真、② 7/30 天转化纯度、③ GSC（`date×device×country×page` + 匿名长尾词说明）、④ 宽表（**锁定 `landingPage` + `Organic Search / google`，`n < 100` 置灰排序并附 Wilson 95% 区间**）；
  2. 样本达标后叠加扩展模块：⑤ 微转化漏斗（优先 `v1beta` `runReport`）、⑥ 后端同源 `HttpOnly` Cookie 脱敏归因与 `/healthz` 对账、⑦ 机会词与爬虫巡检、⑧ AI 引荐双口径（GA4 原生 `AI Assistant` + 自定义正则）与发版标线、⑨ SQLite 历史同比与脱敏 AI 简报。
- **致命红线**：严禁误用 GA4 `pagePath` 代替 `landingPage` 合并 GSC，严禁把社媒辅助点击或非目标分流混入核心转化率；后端对账严禁拉取任何客户 PII 原文。
- **详看细则**：[`docs/02-modules-and-metric-accuracy.md#w3`](./docs/02-modules-and-metric-accuracy.md#w3--核心-9-大分析模块与跨源合表)

### W4 · 统计防失真口径与高阶日志清洗
- **核心目标**：既挡住历史自测、合规扫描器与恶意爬虫污染决策，也杜绝分析代码自身引入双计、稀释、跨时区错位与误杀真访客。
- **主线动作**：
  1. 前置升级 **GA4 2026-09 `Hostname Include` 白名单 + 冷启动 `Device-based` 报告身份**，并默认启用 **三层洁净过滤开关**（生产主域锁定、正式起始日截断、目标市场/非内部流量 + 合规扫描器去噪）；
  2. 落实 **8 条统计防失真红线**：非静态净合表、内存盐哈希跨天去重、纯自测窗口防回退、UTC/PT 对齐与半日标注、系统文件/非 `GET` 剔除与 ISO 归一化、同屏一致分子分母、**GSC 4 信号机器人点击预警**、**4 天滚动回补与 `n < 100` 样本门控**；
  3. 边缘与源站协同清洗：迁移至 Google **`common-crawlers.json`** 并补 Anthropic/Perplexity `.ai` JSON（`Web Bot Auth` 仅作辅助信号）、Cloudflare AI Crawl Control 选 **`Disallow AI Training`** 勿误拦 `Googlebot`、Free 限速保护共享 NAT、离线免费 ASN 标 `datacenter_suspected`、锁旧浏览器正则上界、核验爬虫/缺失图标优先于 `404` 与 WebP+JPG 双图扒站指纹。
- **致命红线**：严禁把静态缓存直出混入恶意率分母或直接相加边缘与源站 404；严禁仅凭 UA 封杀真搜索/AI 助手，或把 `404` 排在已核验爬虫与缺失静态图标之前导致真访客整日连坐被抹除。
- **详看细则**：[`docs/02-modules-and-metric-accuracy.md#w4a`](./docs/02-modules-and-metric-accuracy.md#w4a--统计口径防失真与前置防污染) · [`docs/03-bot-log-hygiene-and-console-ux.md#w4b`](./docs/03-bot-log-hygiene-and-console-ux.md#w4b--边缘反爬6-级行为日志清洗与防误杀)

### W5 · 控制台可视化与跨平台前端工程
- **核心目标**：让趋势图、指标卡与交互体验在 Windows / macOS 与不同分辨率下同样准确克制，不因图表过冲、同轴压扁或请求竞态误导判断。
- **主线动作**：
  1. 同屏 KPI 卡、分流条与日柱图严格共享一套分子分母，筛选项按互斥全集划分；量级悬殊指标采用独立纵轴分面同步趋势（Small Multiples）；
  2. 累计与零基线折线改用 **Fritsch-Carlson 单调三次 Hermite 样条（`monotoneX`）**消除过冲；
  3. 修复 Windows Chromium 1px 纵向假滚动条，查询链路加 `AbortController` + 序列号守卫防竞态覆写，事件监听防重复泄漏，弹出层互斥并支持 `Esc`/点空白关闭，Markdown 简报预览先转义再渲染，`900–1180px` 做紧凑单行排版。
- **致命红线**：严禁在累计/零基线折线图使用易过冲的普通 Catmull-Rom 样条；严禁把几百次爬虫与十几位真人访客压在同一 Y 轴；严禁快切站点/天数时无并发取消保护。
- **详看细则**：[`docs/03-bot-log-hygiene-and-console-ux.md#w5`](./docs/03-bot-log-hygiene-and-console-ux.md#w5--控制台前端可视化与跨平台工程避坑)

### W6 · 落地节奏、避坑速查与验收红线
- **核心目标**：按冷启动友好的 **Phase 0 → Phase 3** 小步快跑，每一阶段都有可复现的验收标准、清晰的人机分工与严格的脱敏防泄露审计。
- **详看细则**：[`docs/04-pitfalls-and-checklists.md`](./docs/04-pitfalls-and-checklists.md)

---

## 四、专题子页与可执行契约总索引

| 文件 | 核心内容 | 对应模块 |
|---|---|---|
| [`schema/sqlite-v1.sql`](./schema/sqlite-v1.sql) | 栈无关 SQLite DDL 契约（含显式时区表名、`data_state` 成熟度、分区快照索引、零 PII） | `W1` / `W3` |
| [`tests/golden-fixtures.json`](./tests/golden-fixtures.json) | 8 组栈无关黄金测试夹具（纯自测回退、跨层净合表、Firefox 155、Wilson CI、GSC 机器点击、`landingPage` 关联、RUM 采样） | `W1`–`W4` |
| [`docs/01-auth-network-and-local-security.md`](./docs/01-auth-network-and-local-security.md) | Local-First 架构、多站隔离与 4 天回补、A/B/C 三档授权、`doctor` 与 CF Free GraphQL 边界、回环安全与 GDPR 内存清洗 | `W1` `W2` |
| [`docs/02-modules-and-metric-accuracy.md`](./docs/02-modules-and-metric-accuracy.md) | 9 大模块（`landingPage` 关联 / 第一方线索桥 / AI 双口径）、GA4 2026 前置核对、8 条统计防失真红线 | `W3` `W4A` |
| [`docs/03-bot-log-hygiene-and-console-ux.md`](./docs/03-bot-log-hygiene-and-console-ux.md) | 2026 爬虫 IP JSON 与 AI Crawl Control 避坑、CF Free GraphQL/RUM、离线 ASN 与防误杀、成熟图表库选型与前端暗坑 | `W4B` `W5` |
| [`docs/04-pitfalls-and-checklists.md`](./docs/04-pitfalls-and-checklists.md) | 冷启动 Phase 0–3 路线、19 类高频大坑速查表、W1–W5 验收总表、人机协作边界与脱敏防泄露自检 | `W6` / 全局 |
