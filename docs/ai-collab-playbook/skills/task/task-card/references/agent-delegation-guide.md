# Agent 委派机制指引

> 阶段 1 动作：适合 Agent 的任务标记 `agent-pickable`，由 DEV 认领后委派，Agent 不直接认领。
> 对应 Playbook [02 §4](../../../../02-task-breakdown.md)、[02 §5](../../../../02-task-breakdown.md)。

---

## 1. 哪些任务适合标记 agent-pickable

✅ 适合：
- 有明确输入输出的格式转换、迁移、样板代码生成
- 有完整测试用例的纯函数实现
- 已定义清晰的 bug 复现 + 修复（带复现用例）
- 文档生成、注释补全、依赖升级

⚠️ 谨慎（需人监督）：
- 跨模块重构、接口变更
- 涉及安全/鉴权/支付的逻辑

❌ 不适合：
- 架构决策、需求澄清
- 没有验收标准的"探索性"任务
- 涉及外部不可控系统（线上数据迁移等）

---

## 2. 标记方式

在任务卡的「类型」栏勾选 `agent-pickable`：

```markdown
## 类型
- [ ] 人工任务
- [x] `agent-pickable`（AI Agent 可认领，由 DEV 认领后委派给 codeagent/dsh）
```

---

## 3. 委派流程

```
任务卡标记 agent-pickable
  → DEV 认领任务（更新任务卡"状态与认领"段：认领人 + 状态 in-progress）
    → DEV 委派给 codeagent/dsh 执行
      → Agent 产出代码
        → DEV 审查 AI 生成代码（逐行理解）
          → DEV 提交 MR（标注 AI 协作声明）
            → 走正常 MR 审查流程
```

**关键规则**：
- Agent **不直接认领任务**，必须由 DEV 认领后委派
- 未标记 `agent-pickable` 的任务**不得委派给 Agent**
- DEV 对 AI 产出负责：逐行理解、本地跑通、MR 标注 AI 协作声明

---

## 4. 委派时的上下文交接

DEV 委派给 Agent 时，必须提供：
1. 任务卡链接（含需求上下文三块）
2. 涉及代码仓与改动范围
3. 验收标准
4. `.collab/config.md` 与 `.collab/context.md` 位置（Agent 读项目约束）
5. `do-not-touch.txt` 路径（Agent 知道哪些不能改）

---

## 5. AI 工具与层级对应

| 工具 | 层级 | 适用场景 | 委派要求 |
|------|------|---------|---------|
| dsh | L1 | 补全/对话/问答 | 全员可用 |
| codeagent | L2 | 代码生成/修改 | DEV 认领后委派 |
| nis-codeagent | L2/L3 | 基于 OpenCode/Ralph Flow 的自主编码 | ML 批准 + 限定任务范围 + 阶段性门禁 |

> L2/L3 Agent 使用需 ML 批准，并限定任务范围。