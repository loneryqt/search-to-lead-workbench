# W6 实操与避坑：落地节奏、踩坑速查、验收总表与人机边界

> [← 上一页：W4B–W5 日志清洗与前端可视化](./03-bot-log-hygiene-and-console-ux.md) · [返回主线 DIRECTION.md](../DIRECTION.md) · [文档地图](../README.md#文档地图主线--4-个专题子页--2-个栈无关契约)

本页汇总工作台的 **四阶段（Phase 0 → Phase 3）冷启动落地路线**、**按症状反查的高频避坑表**、**W1–W5 完整验收清单**、**人机分工边界**与**公开/开源前脱敏防泄露自检**。

---

## 一、推荐落地节奏（冷启动友好：Phase 0 → Phase 3）

> **冷启动统计现实**：新站上线前 30 天背景底噪常见每日 200–1,000 次，真实访客占 1%–2% 属正常稀释现象；在单页 `n < 100`（95% 区间宽达 25–44 个百分点）前，切忌把精力砸在漏斗流失率与 AI 参谋周报上。

1. **Phase 0（第 10–14 天 · 上游止血与定性观察哨）**：
   - GA4 切换 **2026-09 `Hostname Include` 白名单**与 **`Device-based` 报告身份**，关联 GSC 并在 Library 发布 `Generative AI pages report`；查源站日志确认 Cloudflare 未因 `Block` Training 误拦 `Googlebot` / `OAI-SearchBot` / `Claude-SearchBot` / `PerplexityBot`；
   - 在网站同源同 IP 服务端补轻量 **`HttpOnly; SameSite=Lax` Cookie + 表单隐藏字段**，锁死首批真实询盘的首次/末次着陆页与 UTM；
   - 挂载免费真人录屏工具（如 **Microsoft Clarity** 或 **PostHog 免费档**，注意欧盟合规模式）看 10 个真人回放，效率远胜盯小样本漏斗。
2. **Phase 1（第 15–45 天 · 精简 MVP + 契约固化）**：
   - 按随仓 **[`schema/sqlite-v1.sql`](../schema/sqlite-v1.sql)** 建库并跑通 **[`tests/golden-fixtures.json`](../tests/golden-fixtures.json)** 8 组回归断言；
   - 优先用 **B 档服务账号** + `doctor` 自检（含 `returnPropertyQuota`），每日**回溯 4 天幂等 `UPSERT`** 沉淀历史；
   - 上线 **① 实时验真 + ③ GSC（前置 4 信号机器人点击预警）+ ⑥ 升级版脱敏线索归因汇总**，并按需接入 VPS 远端内存清洗（更新 `common-crawlers.json` + 离线免费 ASN，仅回传脱敏 JSON）。
3. **Phase 2（第 46–90 天 · 日均真实访客 >30–50 人，解锁合表宽表）**：
   - 启用锁定 **`landingPage` + Google Organic** 口径的 **④ Search-to-Lead 宽表**（强制 `n < 100` 门控 + Wilson 95% 区间）与 **⑧ AI 引荐双口径 + 发版标线**；
   - 如需跨层防攻击合成，挂载兼容 Cloudflare Free 的 `firewallEventsAdaptive` + 短窗 `sampleInterval = 1` RUM 适配器；图表优先用成熟轻量库（ECharts / Observable Plot）。
4. **Phase 3（单页月真实访客 >300–500 人 · 规模化漏斗与产品化）**：
   - 再启用 **⑤ 微转化漏斗**（优先 `v1beta` `runReport` 聚合而非 `v1alpha` `runFunnelReport`）、**⑦ 高级机会词**、**⑨ 脱敏 AI 参谋周报**与多站矩阵；如需对外发布，提交 `analytics.readonly` + `webmasters.readonly`（Sensitive 级、免 CASA）Google OAuth 验证开放 A 档一键授权。

---

## 二、跨模块高频大坑速查表（按症状反查）

| 常见症状 / 报错 | 真实根因 | 正确修法 | 所属模块 |
|---|---|---|---|
| 桌面 OAuth 授权成功却回跳失败或 CLI 报 TLS 超时 | 浏览器走了代理但终端没走代理，或代理未把 `127.0.0.1`/`localhost` 设为直连绕过 | 显式配 `HTTP_PROXY`/`HTTPS_PROXY`（或开 TUN），并将 `127.0.0.1`/`localhost` 加入代理 Bypass | `W2` |
| 本地工作台每隔 7 天就强制要求重新登录 Google | GCP OAuth 同意屏幕停留在 `Testing` 状态，Refresh Token 固定 7 天过期 | 自用工作台切至 `Production` 并重新授权一次（未验证自用限 100 用户）或改用 B 档服务账号 | `W2` |
| 调 GA4 Data API 报表报 `403 ACCESS_TOKEN_SCOPE_INSUFFICIENT` | OAuth 只授了 `analytics.edit`，漏了 `analytics.readonly` | 同项目启用 Admin + Data API，并同时申请 `analytics.edit` 与 `analytics.readonly` | `W2` |
| Windows 通过 `ssh` 远程跑日志解析脚本直接报 `spawn ENAMETOOLONG` | 把长 Python/Shell 脚本 Base64 拼进了命令行参数超出 Windows 长度限制 | 改经 `ssh ... -- <host> 'python3 - <args>'` 通过 `stdin` 管道直传，并强制校验主机名防选项注入 | `W2` |
| 看板恶意率被稀释得很低，或边缘与源站 404 相加偏高 | 把 80%+ 静态缓存直出塞进分母，且边缘与源站 404/403 直接相加双计 | 非静态总入口 = `边缘净硬拦（扣源站 403/429）+ 源站非静态回源`，仅对日期交集合成；静态缓存单独徽标展示 | `W4A` |
| 切到 7 天点一次同步，切回 28 天后日均去重访客突然暴跌 | 短窗口同步清空并覆盖了长窗口跨天去重表，查询未校验起止日期命中 | 同步固定拉满最长窗（如 28 天），内存盐哈希实算并双端校验 `start_date`/`end_date`，不匹配显式降级 | `W4A` |
| 某时间窗全为本地自测，开启「去自测」反而把自测全放回来了 | 剔除自测地区得到空数组，代码用 `rows.length > 0` 错误触发了主表回退 | 改查窗口内国家表是否存在**任意国家行**决定是否回退；无国家维度子表显式标「全地区口径」 | `W4A` |
| 副站/零追踪静态站页面或 AI 简报出现 `NaN`，或切换站点总览数字跳变 | 零追踪站缺失字段未兜底；多站汇总共用了当前站起始日；快照全局 `LIMIT` 顶掉副站 | 零追踪站显式有限非负整数兜底并按能力开关出简报；各站独立起算日；SQLite 快照按 `site_id` 分区保留 | `W1` |
| 凌晨高危扒站告警失踪，或发版当天刚过几小时就亮“流量腰斩”红灯 | 源站日志未按 `%z` 归 UTC、本地跨日日期过滤吞掉 UTC 告警、未结束当日直比前 3 日日均 | 日志按 `%z` 归 UTC；48h 告警用 `Date.now() - 48h`；发版对比含未结束 UTC 当日时标「当日进行中」 | `W4A` |
| Cloudflare 边缘规则拦 `AhrefsBot`/`SemrushBot` 却依然放行 | 商业 SEO 爬虫多位于 `cf.client.bot` 白名单，阻断规则误加了 `not cf.client.bot` | 商业情报/采集工具的自定义阻断规则刻意不加 `not cf.client.bot`，可配合 `robots.txt` 降噪 | `W4B` |
| 日志清洗把最新 `Firefox 150+` 或请求缺失 `/favicon.ico` 的真访客整日抹除 | 古董浏览器正则未锁低版本上界；`404` 判定排在核验爬虫与静态图标之前触发同 IP 连坐 | 旧浏览器正则锁死低版本上界并配未来版本单测；核验爬虫、`Self-QA` 与缺失静态资源优先于 `404` | `W4B` |
| 累计曲线在平台期“先升后降”甚至穿破 0 轴，或 Windows 标签栏多出 1px 滚动条 | 普通 Catmull-Rom 样条过冲；`overflow-x: auto` 隐式激活 `overflow-y: auto` 叠 `bottom: -1px` | 改用 Fritsch-Carlson `monotoneX` 单调样条；底线改 `bottom: 0` + `overflow-y: hidden; scrollbar-width: none;` | `W5` |
| 快速切换站点或天数时，页面闪回前一个站点的旧数据 | 并发异步请求无取消或序列号保护，慢响应反覆写新状态 | 所有查询配 `AbortController` + 递增序列号守卫，只提交最新序号的响应 | `W5` |
| GSC 首页外深层排名突然狂飙高点击且宽表显示“零转化” | 2026 年末 GSC 桌面端机器“幽灵点击”（实测部分页面约 95% 未到站）穿透了官方过滤 | 按 `date×device×country×page` 建表并启用 4 信号预警，命中 ≥2 项自动隔离不参与 CRO 排序 | `W4A` |
| 模块 ④ 宽表里 `/contact` 独占全部转化，文章/方案着陆页全是 `0` | 跨表合并误用了 GA4 `pagePath`（提交页）且漏滤 `Organic Search / google` | 硬性锁定 GSC `page` `LEFT JOIN` GA4 `landingPage`，并限定 Google 自然搜索渠道 | `W3` |
| 调 Cloudflare Free GraphQL 报无权限，或长窗 RUM 数值全是 10 的倍数 | `firewallEventsAdaptiveGroups` 仅限 Pro+；跨长窗查 RUM 触发 10x ABR 采样 | 改用 `firewallEventsAdaptive` 本地聚合；RUM 切 ≤4–7 天短窗并核查 `avg { sampleInterval } = 1` | `W2` / `W4B` |
| 源站按旧 `googlebot.json` 拉白名单却逐渐漏识别真 Googlebot | 2026-03 起 Google 已迁址并更名为 `common-crawlers.json`，依赖旧 URL 或未跟随重定向易失效/陈旧 | 切换至 `/crawling/ipranges/common-crawlers.json`，补齐 Anthropic/Perplexity JSON 并配合 FCrDNS | `W4B` |
| Cloudflare 开启拦截 AI Training 后，`Googlebot` 突然全站 `403` | 选了硬 `Block` Training，连带阻断兼具搜索与训练属性的多用途爬虫 | 对 Accountable 爬虫改选 **`Disallow AI Training`** 而非硬 `Block`，查源站日志验证 `200 OK` | `W4B` |
| 跨国/冷启动期 GA4 报表大片消失，或把 EU 访问日志拉回本机踩 GDPR 红线 | 开启 Google Signals 触发低流量数据阈值；动态 IP 属个人数据跨境转移 | 冷启动 GA4 报告身份设 `Device-based`；盐哈希、ASN 查表与 6 级清洗 100% 在远端 VPS 内存完成 | `W2` / `W4A` |

---

## 三、W1–W5 完整验收清单（交给 AI 与人工逐项勾核）

### W1 · 架构底座与多站隔离
- [ ] 全本地运行，已按 [`schema/sqlite-v1.sql`](../schema/sqlite-v1.sql) 落实显式时区表名与 `data_state`（每日回溯 4 天幂等 `UPSERT`），零客户 PII 原文、零裸访客 IP；业务事件与漏斗步骤全部外置，无单行业硬编码；
- [ ] 已跑通 [`tests/golden-fixtures.json`](../tests/golden-fixtures.json) 中的 8 组栈无关边界断言；多站各自独立起算基线、SQLite 快照按 `site_id`/`zone_label` 分区保留；零追踪站点无 `NaN`/`undefined`。

### W2 · 授权、网络与本地回环安全
- [ ] `doctor` 自检全绿：3 个 Google API 连通性、代理/`127.0.0.1` 绕过、Scope 完整度、GA4 `returnPropertyQuota`（防 14,000/h 超限）与媒体资源按域名/`G-XXXX` 精确匹配全部通过；
- [ ] 优先选用 B 档服务账号，或将 OAuth Audience 切 `Production`（无 7 天过期风险）；Cloudflare Free 适配器未误调 Pro+ 专属 `firewallEventsAdaptiveGroups`，且 RUM 核查 `avg { sampleInterval } = 1` 与状态码加总零截断；
- [ ] 本地回环服务仅监听回环地址，强校验 `Host`、`Origin` + 自定义 CSRF 头、严格 `CSP` 与 `Cache-Control: no-store`；OAuth `state` 纯内存且先于 `?error=` 校验；`.env` 拒绝换行并走临时文件 `0600` 原子替换；出站 HTTP 设响应体积上限；
- [ ] 若启用远程日志拉取：远端脚本经 `ssh ... -- <host>` 的 `stdin` 管道传输，参数白名单校验拒绝 `-` 开头；**24h 轮换盐哈希、离线 ASN 查表与 6 级聚合 100% 在 VPS 内存完成**，仅回传脱敏计数 JSON（`logrotate` 留 7–14 天）。

### W3 · 9 大分析模块与跨源合表
- [ ] ① 实时 30 分钟验真、② 7/30 天转化纯度、③ GSC 词与页（`date×device×country×page` + 匿名词说明）、④ Search-to-Lead 落地页宽表（锁定 **`landingPage` + `Organic Search / google`**，禁用 `pagePath`）均已联调通过；社媒辅助互动与非目标分流未混入核心转化率；
- [ ] 若启用 ⑤ 漏斗，优先基于稳定 `v1beta` `runReport`；若启用 ⑥ 后端对账，已评估/接入同源 `HttpOnly` Cookie + 隐藏字段的脱敏 `lead_attribution_agg` 与 `/healthz`；⑧ 并行展示 GA4 原生 `AI Assistant` + 自定义正则双口径；⑨ AI 简报零 PII 且按能力开关输出。

### W4 · 统计防失真口径与日志清洗
- [ ] GA4 已启用 2026-09 `Hostname Include` 白名单与冷启动 `Device-based` 报告身份；默认开启生产主域、上线起始日、非内部流量三层洁净开关与合规扫描器去噪；
- [ ] 通过单测验证：非静态净合表无 404/403 双计且静态缓存不稀释恶意率；跨天盐哈希去重校验双端起止日期；纯自测地区窗口不触发错误回退；UTC/PT/本地跨时区与半日进行中标注无误；系统协议 `.txt` 与非 `GET` 已剔除且 ISO 国家代码已归一化；**GSC 4 信号机器人点击预警**与 **`n < 100` Wilson 95% 区间门控**生效；
- [ ] 若启用日志清洗与边缘防护：已迁至 `common-crawlers.json` 并补 Anthropic/Perplexity `.ai` JSON（`Web Bot Auth` 仅作辅助信号）；Cloudflare AI Crawl Control 选用 `Disallow AI Training` 未误拦 `Googlebot`；旧浏览器正则不误杀 `Firefox 150+` / 高版本 Chrome；核验爬虫、`Self-QA` 与缺失静态图标优先于 `404` 不触发连坐；离线免费 ASN 已标出 `datacenter_suspected`；WebP+JPG 双图扒站指纹与无 `Referer` 并发探测可识别且不误杀正常共享 NAT。

### W5 · 前端可视化与跨平台工程
- [ ] 同屏 KPI 卡、分流条与日柱图共用分子分母，筛选胶囊总和恒等于明细行数；量级悬殊指标采用独立纵轴分面同步趋势；
- [ ] 累计与零基线折线使用 `monotoneX` 无过冲；Windows 下标签栏无 1px 纵向假滚动条；快切站点/天数无竞态覆写；持久容器无重复监听泄漏；弹出层互斥支持 `Esc`/点空白关闭；Markdown 预览已先转义再渲染；`1024×768` 首屏排版紧凑不崩。

---

## 四、人机协作红线（AI 自主做 vs 必须由人亲自确认）

| 交给 AI 自主实现与验证 | 必须由人亲自操作或明确授权 |
|---|---|
| Local-First 后端 API、SQLite Schema 与分区裁剪、外置 `events.config.json` 设计 | Google / GCP / GA4 / GSC / CDN 账号登录、2FA、Passkey 与人机验证 |
| 编写 `doctor` 自检、代理注入、回环安全中间件、Windows `ssh` `stdin` 管道与防失真单测 | 在 GCP 控制台下载 `client_secret.json`、切 `Production` 或为服务账号授予 GA4/GSC 只读权限 |
| 实现 ①–⑨ 模块聚合、6 级日志清洗规则、`monotoneX` 图表、并发守卫与脱敏周报导出 | 配置真实生产只读密钥/SSH 密钥、修改线上 CDN WAF 规则或提高付费 API 配额上限 |
| 全仓脱敏扫描、自动化端到端回归（不污染生产 GA4）与独立代码交叉审查 | 对外发布公开仓库、`git push`、打 tag 或向第三方分享导出的业务简报 |

---

## 五、公开 / 开源前脱敏与密钥防泄露自检清单

若你要将自己的工作台实现或蓝图二次改造后对外公开，提交前务必执行自动化全仓扫描：

- [ ] `.gitignore` 已排除 `.env`、`.env.*`（仅保留 `.env.example`）、`client_secret*.json`、`service-account*.json`、`*.db` / `*.sqlite*`、导出报告与日志目录、`.obsidian/`；
- [ ] 全文检索确认零真实域名/子域、零公司名/个人邮箱、零服务器 IP/端口/SSH 别名、零 GCP 项目 ID/号、GA4 媒体资源/衡量 ID、CDN Zone/Ruleset ID 或 OAuth Secret / Refresh Token；
- [ ] 零本机盘符或用户目录私有绝对路径（如 `C:\Users\<name>\...`、`/Users/<name>/...`）、零真实客户明细或可反推单一私有业务的内部规则细节。

---

> [← 返回主线蓝图 DIRECTION.md](../DIRECTION.md) · [返回仓库首页 README.md](../README.md) · [全链路建站姐妹仓 search-to-lead ↗](https://github.com/loneryqt/search-to-lead)
