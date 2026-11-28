# 新人 Onboarding 路径

> 阶段 3 动作：新人加入团队后，按本路径走一遍，1 个工作日内跑通本地构建并理解模块边界。
> 对应 Playbook [06 文档与知识管理](../../../../06-docs-knowledge.md)。
> 验证信号：新人按此路径 1 天内能跑通本地构建并理解模块边界。

---

## 第一步：了解项目全貌（30 分钟）

读公共仓项目级文档，建立全局认知：

1. [product-intro.md](../../../../../../project/product-intro.md) — 本产品是什么、核心能力模块
2. [architecture-overview.md](../../../../../../project/architecture-overview.md) — 架构总览、模块全景、调用关系、技术栈
3. [business-overview.md](../../../../../../project/business-overview.md) — 业务全貌、模块间关联（已交付存量业务）
4. [glossary.md](../../../../../../project/glossary.md) — 业务术语与缩写（遇到不懂的名词查这里）
5. [module-ownership.md](../../../../../../project/module-ownership.md) — 谁负责什么模块（找到你的模块和 ML）

**读完你应该知道**：
- 本产品有哪些业务模块（见 business-overview.md 模块编号）
- 各代码仓各自承载什么
- 你要加入哪个仓、谁是你的 ML

---

## 第二步：了解协作规范（30 分钟）

读 Playbook 关键章节，知道"怎么干活"：

1. [01 角色与 RACI](../../../../01-roles-raci.md) — 你的角色（DEV/ML/QA）的职责
2. [02 任务分解与认领](../../../../02-task-breakdown.md) — 任务粒度三标准、认领流程
3. [04 提交与 MR 规范](../../../../04-commit-pr.md) — commit 前缀、MR 模板
4. [05 代码审查](../../../../05-code-review.md) — 审查标准、必检项
5. [agent-delegation-guide.md](../../../task/task-card/references/agent-delegation-guide.md) — AI 工具怎么用、agent-pickable 怎么委派

**读完你应该知道**：
- commit 前缀怎么写（`AR<工单号>: 描述`）
- MR 描述要填什么（变更说明、需求上下文、AI 协作声明）
- 代码审查哪些是必检项

---

## 第三步：拉代码、跑通本地构建（2-3 小时）

### 通用步骤

```bash
# 1. 拉公共仓
git clone <common-repo-url>

# 2. 拉你负责的代码仓
git clone <code-repo-url>

# 3. 以 common-repo 目录为工作区创建 Agent 会话，说「初始化」
#    （DSH：新建会话时工作区选 common-repo 路径；命令行：cd 后启动）
#    Agent 自动完成：skill 挂载（仓根下 .dsh/.agents/.cac 的 skills/，平铺 junction）
#    → git-mm 预装 → 引导你配置 workspace.local.json（Agent 代填路径，你确认）
#    之后说「开始」即可进入日常流程

# 4. 读代码仓 .collab/ 目录
#    - .collab/config.md → 构建/测试命令、允许/禁止目录
#    - .collab/context.md → 本仓模块职责、技术栈、已知坑
#    - .collab/do-not-touch.txt → 不能改的路径
```

> ⚠️ 初始化时务必完成 workspace.local.json 配置，否则后续 skill 不知道文件该放哪里。

### 各仓构建命令

<!-- 通用化说明：下表由各团队初始化时按实际填写（来源：各仓 .collab/config.md §5）。 -->

| 仓 | 构建 | 测试 |
|----|------|------|
| <!-- 仓库名 --> | <!-- 构建命令 --> | <!-- 测试/lint 命令 -->

> 详细命令见各仓 `.collab/config.md` §5。

**跑通标志**：本地构建成功，测试通过（或 lint 无报错）。

---

## 第四步：理解模块边界（1-2 小时）

1. 读你所在仓的 `.collab/context.md` → 了解本仓有哪些模块、各自职责
2. 读你负责模块的 `README.md`（如果有）→ 了解模块目录结构、依赖、已知坑
3. 读 `.collab/adr/README.md` → 了解已有的架构决策
4. 找你的 ML 确认：你负责哪个模块、当前在途需求是什么

**理解标志**：能说清"我负责的模块做什么、不做什么、跟哪些模块有接口"。

---

## 第五步：认领第一个任务（半天内）

1. 看 [tasks/需求冲突前置识别表.md](../../../../../../tasks/需求冲突前置识别表.md) → 了解当前在途需求
2. 找 ML 分配一个适合新人的入门任务（小粒度、独立可验收）
3. 按 [任务卡模板](../../../../../../tasks/任务卡模板.md) 创建任务卡
4. 按 commit 前缀规范提交、按 MR 模板提 MR
5. 走一次完整的审查流程

**完成标志**：第一个 MR 被 approve 并合并。

---

## 卡点排查

| 问题 | 去哪找答案 |
|------|----------|
| 业务术语不懂 | glossary.md |
| 不知道模块归属谁 | module-ownership.md |
| 构建跑不通 | `.collab/config.md` §5 或问 ML |
| 不知道哪些不能改 | `.collab/do-not-touch.txt` |
| 不确定任务粒度 | Playbook 02 §1 三标准 |
| commit 被拒 | commit 前缀不符合规范（见 04 §1.1） |

---

## ML 验证清单

新人走完 onboarding 路径后，ML 确认：

- [ ] 新人能说清本产品的业务模块和各仓的职责
- [ ] 新人本地构建跑通
- [ ] 新人能说清自己负责模块的边界
- [ ] 新人第一个 MR 走完完整审查流程
- [ ] 记录新人遇到的卡点，反馈优化本路径