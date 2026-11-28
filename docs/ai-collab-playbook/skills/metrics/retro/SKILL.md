---
name: retro
description: 周复盘引导。按 references/weekly-retrospective-template.md 引导 5 环节复盘（指标趋势+典型 MR+AI 工具反馈+改进点+下一步），结果写入 .progress.md。对应 Playbook 07 度量与改进 §3。
---

# 周复盘引导

## 前置：读取 workspace.local.json

由 ai-collab-runner 路由调用时，`common-repo` 路径已传入，直接使用。单独使用本 skill 时，读取 skills/ 目录下的 `workspace.local.json`（与本 skill 同址，从本 SKILL.md 向上 2 级；找不到时从当前目录向上查找，仍找不到则询问用户，不要瞎猜路径）。

模板在本 skill 目录的 [references/weekly-retrospective-template.md](references/weekly-retrospective-template.md)，状态文件在 `<common-repo>/docs/ai-collab-playbook/.progress.md`。

## 复盘流程

当 DEV 说"周复盘"/"做复盘"，按 [references/weekly-retrospective-template.md](references/weekly-retrospective-template.md) 引导 5 个环节（30-60 分钟）：

### 环节 1：指标趋势（5 分钟）

读取 `.progress.md` 中的指标记录（基线表 W1-W4 + 趋势跟踪 W5+），报告本周 4 指标：
- MR 平均生命周期
- 主干回滚率
- AI 协作提交占比
- AI 协作提交告警引入率

若指标数据未填，提示 DEV 按 [metrics-collection-guide.md](../metrics-calculator/references/metrics-collection-guide.md) 从 CodeHub 取数，并引导调用 `metrics-calculator` skill 自动计算。

### 环节 2：典型 MR 回顾（10 分钟）

选取本周 2-3 个有代表性的 MR（好的和有问题的），引导 DEV 回顾：
- 哪些 MR 审查顺畅？为什么？
- 哪些 MR 被打回？根因是什么？

### 环节 3：AI 工具反馈（10 分钟）

- 本周 AI 介入哪些任务？效果如何？
- AI 代码额外检查发现了哪些问题？
- ADR 识别记录中有哪些决策被归档？

### 环节 4：改进点（10 分钟）

从上面 3 个环节提炼 1-3 个可执行的改进项，写入 `.progress.md` 的"改进实验跟踪表"：

| 改进项 | 假设 | 验证方式 | 状态 | 负责人 | 起 | 止 |
|--------|------|---------|------|--------|-----|-----|

### 环节 5：下一步（5 分钟）

确认下周关注点和优先改进项。

## 输出

复盘结果写入 `.progress.md` 的"周复盘记录"表：

| 周次 | 日期 | 参与人 | 指标摘要 | 典型 MR | AI 反馈 | 改进项 | 下周重点 |
|------|------|--------|---------|---------|---------|--------|---------|

> 复盘的目的是改进，不是记录。每个改进项必须有验证方式和负责人。