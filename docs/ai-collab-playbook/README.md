# AI 时代多人项目开发协作 Playbook

> 面向研发团队/工程师的可落地协作规范。本 Playbook 描述在 AI（编码助手、自主编码 Agent、审查/测试 Bot）深度介入研发流程后，团队如何分工、协作、交付与持续改进。
> 适用：3–50 人研发团队，语言/技术栈无关。文档以通用最佳实践为主，可按团队实际情况裁剪。

---

## 为什么需要这份 Playbook

AI 工具让"单兵产出速度"显著提升，但也带来三个新的协作风险：

1. **责任稀释**：代码由 AI 生成、人工接受，出现问题时"谁负责"变模糊。
2. **上下文断层**：Agent 之间、人与 Agent 之间不共享会话记忆，信息散落在各自上下文里。
3. **质量假象**：代码看起来对、跑得通，但缺乏团队约定与长期可维护性。

本 Playbook 的核心原则：**AI 提速，人对结果负责**。所有规范围绕这一原则展开。

---

## 文档索引

| 编号 | 文档 | 解决的问题 |
|------|------|-----------|
| 01 | [角色分工与职责 RACI](01-roles-raci.md) | 谁干什么、谁拍板、AI 介入后职责如何不塌方、协作节奏与心理安全 |
| 02 | [任务分解与认领](02-task-breakdown.md) | 任务分解与认领；跨 Agent、跨会话工作；需求迭代衔接；冲突处理；角色交接 |
| 03 | [AI Agent 接入与使用规范](03-ai-agent-rules.md) | 何时用、不能用、Prompt/上下文/产物交接、编码告警 |
| 04 | [提交与 MR 规范](04-commit-pr.md) | Commit/MR 格式、可追溯、可回滚 |
| 05 | [代码审查 Code Review SOP](05-code-review.md) | 审什么、怎么审、AI 审查与人审分工、架构与性能一致性 |
| 06 | [文档与知识管理](06-docs-knowledge.md) | 决策记录、ADR、上下文文档化、需求与架构沉淀 |
| 07 | [度量与持续改进](07-metrics-improvement.md) | 度量什么、如何复盘、反思学习与 skill 演进 |

> 说明：原 02（分支策略）、08（CI/CD 质量门禁）已按团队实际情况移除——团队在共同分支开发、走 MR 合并，质量检查由现有流程承载。原 07（冲突处理与协作沟通）内容已拆分归并：冲突处理并入 02，协作节奏与心理安全并入 01，与 Agent 沟通并入 03。章节已重排为 01–07 连续编号。

## 团队脚手架（可直接复用）

| 文件 | 用途 |
|------|------|
| `templates/pull_request_template.md` | MR 模板（含 AI 协作声明） |
| `templates/issue_template.md` | Issue/任务模板 |
| `templates/ai-agent-config.example.md` | AI Agent 项目级配置示例 |
| `templates/adr-template.md` | 架构决策记录模板 |
| `templates/docs-layering/` | 文档分层打样：公共仓 + 代码仓全貌骨架（对应 06 §1） |
| `skills/` | AI 协作流程 skill 体系（10 个 skill 按流程环节分 5 组，以 `ai-collab-runner` 为路由器）：flow/（runner+setup）、task/（task-card）、design/（requirement-design+tech-design）、review/（code-review+git-mr+upgrading-open-source）、metrics/（metrics-calculator+retro）（见 [ai-collab-runner 说明](skills/flow/ai-collab-runner/README.md)） |

---

## 新人如何上手

如果你是新加入团队的成员，建议按以下顺序阅读：

1. **先读 [06 文档与知识管理](06-docs-knowledge.md)** 中的「项目上下文文档」一节：它是"AI 时代的 onboarding 文档"，包含项目定位、模块职责、存量业务全貌、技术栈与术语表，是理解项目约束最快的入口。
2. **读 [01 角色与协作](01-roles-raci.md)**：了解团队角色、谁拍板、协作节奏与心理安全底线。
3. **读 [04 提交与 MR 规范](04-commit-pr.md)**：动手提交前必须掌握的格式与自检要求。
4. **读 [03 AI Agent 使用规范](03-ai-agent-rules.md)**：如果会使用 AI 工具，务必先了解红线与上下文交接要求。
5. 其余章节按需查阅。

---

## 如何落地这份 Playbook

1. **不要一次性全量引入**。按团队当前痛点优先选 2–3 篇先落地（通常建议 04 提交、05 审查、03 AI 使用）。
2. **把 Playbook 纳入仓库**。建议放在仓库根 `docs/playbook/` 或独立 `collab-playbook` 仓库，随代码版本演进。
3. **每条规范都要"可检查"**。无法在 MR/CR 中检查的规范，写明人工检查方式或降级为"建议"。
4. **定期复盘修订**。AI 工具演进很快，建议每季度 review 一次 03、05、07 三篇。

## 一句话原则

> **AI 负责"写得快"，人负责"写得对、能维护、能交接"。规范的存在，是让两者不互相甩锅。**

---

## 落地实施

想了解"本团队怎么从 0 到 1 用起来这份 Playbook"，见 [团队落地实施方案](团队落地实施方案.md)——分阶段引入路径、每阶段动作、责任人、验证信号。

想让流程"自动运转"而不靠人记规范，加载 [`ai-collab-runner` skill](skills/flow/ai-collab-runner/README.md)——它是路由器，DEV 拉下仓库后加载即用，说「开始」「新建任务」「检查MR」「提交MR」「周复盘」等即可自动路由到对应 skill 执行。