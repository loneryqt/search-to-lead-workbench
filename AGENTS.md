---
description: Search-to-Lead Workbench open-source blueprint guardrails (strict de-identification & on-demand doc loading)
---

# Search-to-Lead 工作台专版蓝图仓规则 (`AGENTS.md`)

> 定位：公开开源、**去行业化且技术栈解耦**的 Local-First 本地归因与流量巡检工作台蓝图（MIT License），聚焦已有独立站的数据拉取、口径防失真、本地安全、日志清洗与控制台可视化。主线入口见 [DIRECTION.md](DIRECTION.md)，专题细则见 `docs/01`–`04`。

## 公开开源脱敏铁律（发布/提交前必检）
1. **严禁泄露私有与单行业信息**：不得写入任何真实品牌名、真实域名、公司主体、服务器 IP/端口/SSH 别名、个人邮箱、GA4/GTM/Cloudflare/GCP 账号或规则 ID、真实买家或业务数据及任何密钥/Token。
2. **保持去行业化、非模板与专注工作台定位**：不绑定单一前后端框架代码模板，也不把整站建站步骤（M1–M6）回灌到本仓；整站建设需求统一引导至姐妹仓 [`loneryqt/search-to-lead`](https://github.com/loneryqt/search-to-lead)（脱敏自检对照 [docs/04-pitfalls-and-checklists.md](docs/04-pitfalls-and-checklists.md)）。
3. **对外发布需确认**：未经明确授权不得 `git push`、打 tag 或发布 GitHub Release；提交前先确认 `git status` / `git diff` 不含未审草稿。

## 上下文按需加载原则
- 先读 [DIRECTION.md](DIRECTION.md) 或 [README.md](README.md) 的文档地图，**只按本轮目标读取对应的 `docs/01`–`04` 子页**，避免一次性全量读入全部长文档。
