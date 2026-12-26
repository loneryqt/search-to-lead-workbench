# Changelog

本仓库记录的是**本地归因与流量巡检工作台蓝图原则、架构决策与实战避坑规则**的演进，不维护绑定特定技术栈的模板代码。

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
