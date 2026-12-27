# Search-to-Lead Workbench：交给 AI 落地的本地归因与流量巡检工作台蓝图

> **面向已有网站的独立专版**：如果你已经有运行中的官网、独立站、SaaS、电商站或内容站，不想翻阅整套从零建站/托管/部署指南，只想用 **Google 官方免费 API + 本地 SQLite** 搭一套**数据零外传、口径不失真、能看清“哪组词和哪张页真带来了客户”**的本地分析工作台——这就是为你单独拆出来的精简蓝图。
>
> **不维护绑定单一框架的“开发版”模板代码**。本仓库提供彻底脱敏、去行业化、技术栈解耦的 **Blueprint（工程蓝图）**：把 [`DIRECTION.md`](./DIRECTION.md) 与下方启动指令交给你的 AI 编程助手，让它按你的技术栈、数据源与商业模式裁剪并验收落地。
>
> *如果你同时需要从零建站、信任合规、表单邮件闭环、SEO/GEO 与多地区隐私横幅方案，请前往全链路姐妹仓：[**loneryqt/search-to-lead**](https://github.com/loneryqt/search-to-lead)。*

**[阅读工作台主线 DIRECTION.md](./DIRECTION.md) · [本次审计升级（v1.1.0）](#本版核心亮点v110--2026-12-27) · [复制纯工作台 AI 启动指令](#怎么用3-步交给你的-ai) · [文档地图](#文档地图主线--4-个专题子页--2-个栈无关契约) · [CHANGELOG](./CHANGELOG.md) · [LICENSE (MIT)](./LICENSE)**

---

## 本版核心亮点（v1.1.0 · 2026-12-27）

- **补齐「栈无关可执行契约」（仍零框架模板代码，但防 AI 施工口径漂移）**
  - 新增 [`schema/sqlite-v1.sql`](./schema/sqlite-v1.sql)（显式时区表名、`data_state` 成熟度字段与 4 天滚动回补、多站分区索引、零 PII）与 [`tests/golden-fixtures.json`](./tests/golden-fixtures.json)（8 组核心防失真/反误杀/小样本/GSC 机器点击/RUM 采样边界夹具）。
- **补齐 2026 年末上游污染防线与跨源归因硬锁**
  - 新增 **GSC 4 信号机器人点击预警**（针对 2026 年 10–11 月桌面端幽灵点击暴增），模块 ④ 硬性锁定 GSC `page` `LEFT JOIN` GA4 `landingPage`（限 Google Organic，严禁用 `pagePath`）并内置 **`n < 100` Wilson 95% 区间样本门控**；
  - 升级模块 ⑥ 为可选**同源 `HttpOnly` Cookie + 隐藏字段**第一方线索归因桥（应对 AdBlock、Consent Mode 建模门槛与 Safari ITP 7 天上限），同步对齐 GA4 原生 `AI Assistant`、`Hostname Include`（2026-09）、冷启动 `Device-based` 与 `v1beta` 漏斗建议。
- **更新 2026 爬虫生态、Cloudflare Free 边界与冷启动 Phase 0–3 路线**
  - 更新 Google **`common-crawlers.json`** 迁址预警、Anthropic/Perplexity `.ai` 官方 IP 清单、校准 `Web Bot Auth`（RFC 9421）定位，补入离线免费 ASN（`datacenter_suspected`）与 GDPR 动态 IP **VPS 内存清洗**硬约束；
  - 明确 Cloudflare Free 禁查 `firewallEventsAdaptiveGroups`（改用 `firewallEventsAdaptive`）与短窗 RUM `sampleInterval = 1` 核查，补入 2026-09-15 AI Crawl Control **`Disallow AI Training`** 避坑与冷启动优先复用成熟图表库/免费真人录屏策略。

---

## 为什么单独做一个本地工作台蓝图？

第三方流量估算平台（SimilarWeb / Semrush / Ahrefs 等）本质多是抽样估算，新站没数据、归因颗粒度粗；而原生 GA4 与 GSC 后台割裂、16 个月历史过期、自测与合规扫描器混杂其中，很难直接回答两个最花钱的问题：

1. **哪组搜索词与哪张着陆页真正带来了高意向线索、注册或成交，访客卡在哪一步？**
2. **线上访问里到底多少是真实海外/目标访客，多少是恶意扫描、商业爬虫、合规探针或自测噪音？**

本蓝图把真实生产环境下踩过并独立审计收口的所有架构判断、授权坑、口径雷区、本地安全底线与前端可视化细节浓缩成清晰的分层文档，直接交给 AI 即可按你的环境量身生成可维护的工作台。

---

## 怎么用（3 步交给你的 AI）

1. **打开或新建你的本地工作台项目目录**，把本仓库（[`DIRECTION.md`](./DIRECTION.md) 与 [`docs/`](./docs/)）放进上下文，或让你的 AI 编程助手（Claude Code、Codex、Cursor、Windsurf、Antigravity、Gemini CLI 等）拉取/读取本仓库；
2. **复制下面整段纯工作台启动指令发给 AI**，回答 6 个简短问题；
3. **按 Phase 0–3 冷启动节奏推进**：先完成上游止血与 Phase 1 精简 MVP（GSC + GA4 + 契约建库 + `doctor` 自检），样本达标后再解锁宽表、漏斗与 AI 周报。

```text
请先通读本仓库主线文档《DIRECTION.md》，先不要一次性读取全部子页。本轮只构建“本地归因与流量巡检工作台”，不需要修改我的网站前端建站架构。

第一步：用简洁问题向我确认以下 6 项背景：
1. 我的商业模式与核心转化事件（B2B 询盘 / DTC 电商成交 / SaaS 注册试用 / 服务预约 / 内容订阅，以及当前 GA4 里已有的事件名）；
2. 我计划接入的数据源组合（必选：GA4 + GSC；可选：CDN 边缘分析/WAF、VPS 源站访问日志、后端脱敏业务汇总、Bing Webmaster）；
3. 站点数量与特殊形态（单站还是多站？是否包含不装 GA4 的零追踪合规/展示静态站？）；
4. 我偏好的 Google 授权方式（B 档：gcloud 静默服务账号 / C 档：gcloud + Desktop OAuth JSON / A 档：面向多用户的已过审 OAuth）；
5. 运行环境与偏好技术栈（Windows / macOS / Linux，是否需要配置代理或 TUN 绕过 `127.0.0.1`，偏好 Node / Python / Go + 何种轻量前端）；
6. 我本轮最想先落地的 MVP 模块（实时验真 + 转化纯度 + GSC + 落地页宽表，还是同步加漏斗/爬虫清洗/AI 周报）。

第二步：结合我的回答，输出「Phase 0–1 冷启动 MVP 必做」「Phase 2–3 进阶模块」「当前跳过」三档计划，并明确区分：
- 哪些由你（AI）按对应 docs/ 子页细则自主实现并验收；
- 哪些涉及账号登录、2FA、GCP 控制台操作、授权服务账号权限或配置生产只读密钥，必须由我亲自确认执行。

第三步：方案确认后，只加载本轮阶段对应的 docs/ 专题子页与《docs/04-pitfalls-and-checklists.md》，严格遵守防失真口径、本地回环安全与零 PII 红线，每完成一个阶段给出可复现的验证证据。
```

---

## 文档地图（主线 + 4 个专题子页 + 2 个栈无关契约）

| 文件 | 定位 | 什么时候读 |
|---|---|---|
| [`DIRECTION.md`](./DIRECTION.md) | **工作台主线总览（必读入口）** | 了解 Local-First 架构、数据源分层、W1–W6 核心决策与致命红线 |
| [`schema/sqlite-v1.sql`](./schema/sqlite-v1.sql) | **SQLite 建表契约（栈无关 DDL）** | 建库、核对时区表名后缀、`data_state` 成熟度字段与分区快照索引 |
| [`tests/golden-fixtures.json`](./tests/golden-fixtures.json) | **黄金测试夹具（8 组边界断言）** | 写入任意语言单测，防纯自测回退、跨层双计、Firefox 155 误杀、Wilson CI 与 RUM 采样漂移 |
| [`docs/01-auth-network-and-local-security.md`](./docs/01-auth-network-and-local-security.md) | **W1–W2 底座、授权与本地安全** | SQLite 与 4 天回补、多站隔离、`gcloud` 边界与三档授权、`returnPropertyQuota`、CF Free GraphQL 边界、回环安全与 GDPR 内存清洗 |
| [`docs/02-modules-and-metric-accuracy.md`](./docs/02-modules-and-metric-accuracy.md) | **W3–W4A 功能模块与防失真口径** | 9 大模块（`landingPage` 关联 / 第一方线索桥 / AI 双口径）、GA4 2026 前置核对、8 条防失真红线（含 GSC 4 信号机器点击预警） |
| [`docs/03-bot-log-hygiene-and-console-ux.md`](./docs/03-bot-log-hygiene-and-console-ux.md) | **W4B–W5 日志清洗与控制台前端** | 2026 官方爬虫 JSON、Cloudflare AI Crawl Control、CF Free GraphQL/RUM、离线 ASN 与防误杀、成熟图表库选型与前端暗坑 |
| [`docs/04-pitfalls-and-checklists.md`](./docs/04-pitfalls-and-checklists.md) | **W6 踩坑速查与验收总表** | 冷启动 Phase 0–3 路线、19 类高频大坑速查、W1–W5 逐项验收清单、人机分工边界与脱敏防泄露自检 |

---

## 6 个模块速览（说人话版）

| 模块 | 说人话：解决什么问题 | 深入细则 |
|---|---|---|
| **W1 · 架构底座与多站隔离** | 数据全存本机 SQLite 不外传、突破 GSC 16 个月限制；换行业只改事件配置文件；主站与零追踪副站隔离不串味、不出 `NaN` | [01-auth-network-and-local-security.md](./docs/01-auth-network-and-local-security.md#w1--架构底座配置驱动与多站隔离) |
| **W2 · 授权、代理与本地安全** | 免外币信用卡跑通 Google 官方 API，告别 7 天掉登录与代理卡死；锁死回环 Host/Origin/CSRF 与 Windows `ssh` 管道安全 | [01-auth-network-and-local-security.md](./docs/01-auth-network-and-local-security.md#w2--授权体系网络代理与本地回环安全) |
| **W3 · 9 大分析模块与跨源合表** | 把实时验真、真实转化纯度、GSC 排名、落地页宽表、漏斗、后端脱敏对账、机会词、AI 引荐与 AI 参谋周报装进一屏 | [02-modules-and-metric-accuracy.md](./docs/02-modules-and-metric-accuracy.md#w3--核心-9-大分析模块与跨源合表) |
| **W4 · 防失真口径与日志清洗** | 杜绝跨层 404 双计、静态缓存稀释恶意率、纯自测窗口反向泄露与跨时区假警报；分清真搜索/AI 助手、商业爬虫与高阶扒站器，不误杀真访客 | [02 口径防失真](./docs/02-modules-and-metric-accuracy.md#w4a--统计口径防失真与前置防污染) · [03 日志清洗](./docs/03-bot-log-hygiene-and-console-ux.md#w4b--边缘反爬6-级行为日志清洗与防误杀) |
| **W5 · 控制台可视化与跨平台 UX** | 消除折线图“先升后降”假过冲、压扁核心曲线的同轴图、Windows 1px 假滚动条与快切站点的数据竞态覆写 | [03-bot-log-hygiene-and-console-ux.md](./docs/03-bot-log-hygiene-and-console-ux.md#w5--控制台前端可视化与跨平台工程避坑) |
| **W6 · 落地路线、速查与验收红线** | 按 Phase 0–3 小步落地；按症状秒查 19 类高频大坑，用 W1–W5 验收总表与脱敏清单收口交付 | [04-pitfalls-and-checklists.md](./docs/04-pitfalls-and-checklists.md) |

---

## 本仓库「不包含」什么

- **不包含整站建设/托管/SEO 改造流程**：如果你还需要从零建站、表单邮件防丢单、Schema/GEO 或欧美隐私横幅，请使用全链路姐妹仓 [**loneryqt/search-to-lead**](https://github.com/loneryqt/search-to-lead)；
- **不维护绑定单一框架的代码模板**：不绑定 Next.js / FastAPI / Express / Go 任一框架，由你的 AI 结合本蓝图按需生成；
- **没有任何私有信息与真实业务数据**：全仓彻底脱敏且去行业化，不含真实域名、主体、IP、账号 ID、规则 ID 或密钥。

## 版本与许可

- 版本历史见 [`CHANGELOG.md`](./CHANGELOG.md)，正式发行版同步发布在 GitHub **Releases**；
- 采用 [MIT License](./LICENSE)，欢迎自由参考、二次改编或直接交给你的 AI 使用。
