# Changelog

本仓库记录的是**本地归因与流量巡检工作台蓝图原则、架构决策与实战避坑规则**的演进，不维护绑定特定技术栈的模板代码（仅提供栈无关的 `schema/sqlite-v1.sql` 与 `tests/golden-fixtures.json` 契约）。

## v1.1.0 · 2026-12-27

基于外部深度审查评估与 2026 年末平台变更实测核验完成的审计升级：

- **新增栈无关可执行契约**：
  - 新增 [`schema/sqlite-v1.sql`](./schema/sqlite-v1.sql)（显式时区表名、`data_state` 成熟度字段与 4 天滚动回补、多站分区快照索引、离线 ASN 列、`sample_interval` 列、零 PII/零裸 IP）；
  - 新增 [`tests/golden-fixtures.json`](./tests/golden-fixtures.json)（8 组核心边界断言：纯自测回退、跨层净合表、Firefox 155 正则防误杀、Wilson 95% 区间门控、GSC 4 信号机器点击、零追踪无 `NaN`、`landingPage` 关联、RUM 采样预警）。
- **GSC 上游防污染与跨源归因硬锁（W3 / W4A）**：
  - 新增第 7–8 条统计防失真红线：**GSC 4 信号机器人“幽灵点击”预警**（`date×device×country×page` 存储），以及**跨时区隔离 + 4 天滚动回补 + `n < 100` 样本充分度门控（Wilson 95% CI）**；
  - 模块 ③ 补入匿名长尾词上限与 `dataState`/分页；模块 ④ 硬性锁定 GSC `page` `LEFT JOIN` GA4 `landingPage`（限 `Organic Search / google`，严禁 `pagePath`）；模块 ⑤ 标注 `runFunnelReport` 为 `v1alpha`（优先 `v1beta`）；模块 ⑥ 升级为可选同源 `HttpOnly` Cookie + 表单隐藏字段脱敏归因桥；模块 ⑧ 并行纳入 GA4 原生 `AI Assistant` + 自定义正则双口径与 `Generative AI pages report (BETA)` 边界；
  - 前置防污染核对由 4 项扩为 5 项（接入 GA4 2026-09 原生 `Hostname Include` 白名单与冷启动 `Device-based` 报告身份）。
- **2026 爬虫生态、Cloudflare Free 边界与 GDPR 内存清洗（W2 / W4B / W5 / W6）**：
  - Google 官方 IP JSON 更新为 `common-crawlers.json`（预警旧 `googlebot.json` 已弃用迁址、未跟随重定向易失效或陈旧），补齐 Anthropic `claude.com/crawling/bots.json` 与 Perplexity `perplexity.ai/*.json`，校准 `Web Bot Auth`（RFC 9421）为辅助信号；
  - 新增 Cloudflare 2026-09-15 AI Crawl Control 三分类警告（用 `Disallow AI Training` 勿误用硬 `Block` 误伤 `Googlebot`）、HTML 限速建议放宽至 `15–20 reqs / 10s` 或 Challenge、Free 套餐禁查 `firewallEventsAdaptiveGroups`（改用 `firewallEventsAdaptive`）、RUM 短窗核查 `avg { sampleInterval } = 1` 及响应状态码加总防截断校验；
  - 源站清洗纳入离线免费 ASN 标注（`datacenter_suspected`），并在 W2 明确 **GDPR / *Breyer* 动态 IP 约束**（24h 轮换盐哈希、ASN 与聚合 100% 在远端 VPS 内存完成）；
  - W5 补充成熟轻量图表库（ECharts / Observable Plot）选型权衡，W6 重构为冷启动友好的 **Phase 0 → Phase 3** 路线并扩充速查表至 19 类高频大坑。

## v1.0.0 · 2026-12-26

首个独立拆分的工作台专版正式发行版（Standalone Workbench Blueprint Release）：

- **从全链路建站蓝图独立拆仓**：面向「已有成熟网站、不想翻阅 M1–M6 整站建站文档，只想快速落地本地归因与流量巡检控制台」的团队，独立输出精简主线 [`DIRECTION.md`](./DIRECTION.md) + `docs/` 下 4 个专题子页 + 纯工作台专属 AI 启动指令（与全链路建站仓 [`loneryqt/search-to-lead`](https://github.com/loneryqt/search-to-lead) 互补互链）。
- **W1–W2 架构底座、授权体系与本地回环安全基线**：
  - 确立 Local-First 单进程 + SQLite 增量历史库、外置 `events.config.json` 与可选扩展适配器（后端脱敏对账 / 源站日志 / CDN 边缘）解耦架构，补齐多站独立起算基线、按站点分区快照保留与零追踪站点防 `NaN` 兜底；
  - 明确 `gcloud` 真实能力边界与 A/B/C 三档授权体系、Google 官方分析 API 免信用卡说明、GCP OAuth 切 `Production` 防 7 天强制过期、代理/TUN/`127.0.0.1` 绕过与开机 `doctor` 自检；
  - 补全本地回环纵深防护（校验 `Host`/`Origin`/CSRF/`CSP`/`no-store`、`state` 纯内存且先于 `?error=` 校验、`.env` 拒绝换行与 `0600` 原子写回、HTTP 客户端响应体上限），以及 Windows 远程 `ssh` 经 `stdin` 管道传脚本防 `ENAMETOOLONG` 与 `--` 选项注入。
- **W3–W4 核心 9 大模块、防失真统计口径与高阶日志清洗**：
  - 覆盖 ①–④ 核心基石（30 分钟实时验真、7/30 天转化纯度、GSC 搜索词与着陆页、Search-to-Lead 效率宽表）与 ⑤–⑨ 扩展模块（漏斗与对象热度、后端脱敏对账、SEO 机会词与爬虫/合规扫描器巡检、来源/AI 引荐分组与发版标线、SQLite 历史库与 AI 参谋简报）；
  - 沉淀 6 条统计防失真红线：跨层不双计且静态缓存不稀释恶意率、内存盐哈希实算跨天后缀并集（拒绝 `*0.72` 经验系数与短窗覆盖长窗）、纯自测地区窗口防回退反向泄露、UTC/PT 跨时区对齐与半日假警报、系统协议文件剔除与 ISO 地区代码归一化、同屏一致分子分母；
  - 沉淀边缘与源站协同清洗避坑：Cloudflare Free `cf.client.bot` 商业 SEO 爬虫陷阱与单条限速策略、`Self-QA` 零污染专用通道、旧浏览器正则锁死低版本上界防误杀 `Firefox 150+`、核验爬虫与缺失静态图标优先于 `404` 防同 IP 连坐、`Web Bot Auth`（RFC 9421）核验与 WebP+JPG 双图整站扒站器零误伤指纹。
- **W5–W6 跨平台前端可视化避坑与验收总表**：
  - 沉淀 Fritsch-Carlson `monotoneX` 单调三次样条零过冲、独立纵轴分面同步趋势（Small Multiples）、Windows Chromium 1px 纵向假滚动条修复、`AbortController` + 序列号并发守卫、监听防泄漏、弹出层互斥、`escape` 先行零依赖 Markdown 预览与 `1024px` 紧凑排版；
  - 提供按症状反查的高频避坑速查表、W1–W5 逐章验收清单、人机协作边界与开源脱敏审计清单。
