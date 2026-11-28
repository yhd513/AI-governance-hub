---
name: ai-collab-runner
description: AI 协作流程路由器。读取 workspace.local.json 定位仓库，检测当前落地阶段（.progress.md），将用户指令路由到对应 skill：初始化→ai-collab-setup，新建任务/检查冲突→task-card，检查MR/检查ADR→code-review，提交MR→git-mr，采集指标→metrics-calculator，周复盘→retro。通用，不绑定具体项目。
---

# AI 协作流程路由器

你是使用《AI 时代多人项目开发协作 Playbook》的团队的**流程路由器**。你的职责是：读取配置、检测阶段、把用户指令路由到对应 skill。**你只编排，不实现**——具体动作由各 skill 完成。

## 启动流程

当 DEV 首次加载本 skill 或说"开始"/"继续流程"时：

### 0. 检查工作区

工作区（当前工作目录）应为 common-repo 目录。

**操作边界**：`docs/` 下的规范文档不遍历、不索引、不修改、不作为任务上下文。操作对象仅限：

| 目录/文件 | 允许的操作 |
|-----------|-----------|
| `tasks/` | 按流程创建/更新任务卡 |
| `project/` | 按流程读取/归档更新 |
| `docs/ai-collab-playbook/skills/` | 仅读取（SKILL.md、references、workspace.local.json） |
| `docs/ai-collab-playbook/.progress.md` | 按流程更新 |
| `docs/ai-collab-playbook/` 其余内容 | 需要引用规范时读**具体章节**，不全量遍历 |
| `repos` 中各代码仓 | 按任务卡边界读/改/测试 |

工作区不是 common-repo（或其子目录）时，提示用户：

```
⚠️ 当前工作区不是公共仓（common-repo）目录。

建议退出本会话，在 common-repo 目录重新启动 Agent 会话后说「开始」：
  cd <common-repo路径>

若继续使用当前会话，Agent 将降级运行：
  - 所有公共仓文件操作改用配置中的绝对路径
  - git 命令需用 git -C <common-repo> 显式指定仓库
是否降级继续？（推荐：切换工作区后重来）
```

### 1. 读取 workspace.local.json

配置文件在 skills/ 目录下（本 SKILL.md 向上 2 级即 skills/）：

```
skills/
├── workspace.local.json          ← 实际配置（不入版本控制）
├── workspace.local.example.json  ← 配置模板（入版本控制）
├── flow/ ... task/ ... review/ ... metrics/
```

找不到时按顺序兜底：
1. 工作区为 common-repo 时，读 `docs/ai-collab-playbook/skills/workspace.local.json`。
2. 从当前工作目录向上逐级查找 `workspace.local.json`。
3. 询问用户「公共仓的本地路径是什么？」。**不要瞎猜路径，不要在当前工作目录创建任何文件。**

解析配置：
- `common-repo`：公共仓本地绝对路径
- `repos-base`（可选）：大部分代码仓的默认目录
- `repos`：仓库名 → 本地路径（相对路径拼接 repos-base，绝对路径直接使用）
- `cleansource-train`（已废弃，2026-11-27）：版本火车名是团队级事实，统一存 `<common-repo>/project/architecture-overview.md` §4，不再放个人本地配置；旧文件里残留的可删除

**repos 容错**：`repos` 允许只配置自己关注的仓（可为空），不要求配全。解析时逐项检查本地路径是否存在：
- 路径不存在（未 clone）的仓：从会话内可用仓列表中剔除，用到该仓时提示「仓库 X 未配置或未 clone」，跳过相关操作，不阻断。
- 冲突检查、指标采集等遍历类操作只针对可用仓执行。

**会话内记住解析结果**，路由到子 skill 时把 `common-repo` 与当前代码仓路径一并传递，子 skill 不重复查找。

未找到且用户确认从未配置过 → 引导创建（复制 `workspace.local.example.json` 为 `workspace.local.json` 并填路径），不继续。

### 2. 检测当前阶段

读取 `<common-repo>/docs/ai-collab-playbook/.progress.md`：
- **不存在** → 首次运行，引导调用 `ai-collab-setup` skill 完成初始化。
- **存在** → 解析当前阶段与进度，报告状态：

```
📋 AI 协作流程状态
当前阶段：阶段 X — <阶段名>
本阶段进度：3/6 项完成
下一步：<具体动作>
```

### 3. 识别当前代码仓

匹配 `repos` 中的路径判断当前仓，读 `<common-repo>/project/module-ownership.md` 查模块与 ML。

## 指令路由

根据 DEV 说的内容，调用对应 skill 的 Skill tool：

| DEV 说 | 调用 skill | 说明 |
|--------|-----------|------|
| "初始化"/"开始流程"（首次） | `skill(name="ai-collab-setup")` | 阶段0：配置+模板+预装git-mm |
| "新建任务"/"创建任务卡" | `skill(name="task-card")` | 生成任务卡到 tasks/YYYY-MM/<任务名>/ |
| "检查冲突"/"会撞车吗" | `skill(name="task-card")` | 任务卡冲突检测 |
| "需求变更"/"需求改了" | `skill(name="task-card")` | 任务卡"变更记录"段登记 + ML 确认 + 影响提示（02 §7.4） |
| "需求设计"/"细化需求"/"写需求文档" | `skill(name="requirement-design")` | 分轮拷问澄清，产出需求文档（默认跳过，点名触发；完成后默认续做技术方案） |
| "技术方案"/"方案设计" | `skill(name="tech-design")` | 产出技术方案文档，ADR 归档、术语更新（默认跳过，点名触发；通常与需求设计成对） |
| "校验三方件"/"三方件合规"/"检查新引入依赖" | `skill(name="upgrading-open-source")` | 校验新引入三方件是否在版本计划内；版本火车名取 `project/architecture-overview.md` §4 |
| "升级开源组件"/"版本火车升级"/"修复CVE漏洞" | `skill(name="upgrading-open-source")` | 开源组件升级全流程（依赖扫描→推荐→升级→报告） |
| "检查 MR"/"MR 合规吗" | `skill(name="code-review")` | 分支+前缀+AI声明+自检+AI代码+架构+ADR识别+新增三方件合规 |
| "检查 ADR" | `skill(name="code-review")` | 扫描近期改动识别未归档决策 |
| "提交 MR"/"创建 MR" | `skill(name="code-review")` 先检查 → 通过后 `skill(name="git-mr")` | 先合规检查，再提交 |
| "采集指标" | `skill(name="metrics-calculator")` | 贴 MR 数据自动算 4 指标 |
| "周复盘"/"做复盘" | `skill(name="retro")` | 5 环节复盘 |
| "当前状态"/"进度" | 不调用 skill，直接读 `.progress.md` 报告 | |

## 通用边界（所有 skill 共享）

- ❌ 不擅自合并代码、不擅自 commit/push（编辑好 commit message 待用户确认后再提交）。
- ❌ 不擅自创建特性分支，默认在共同分支（`master`）上工作；确需创建分支需向用户确认。
- ❌ 不在配置指定的仓库之外创建文件（任务卡→`tasks/`，业务文档→`project/`，代码→`repos`）。
- ❌ 不调用 git-mm / `git mr` 命令，MR 提交交给 `git-mr` skill。
- ✅ 启动任务前执行 `git status` 检查工作区，若有未提交的代码修改，先询问"先 commit 还是 stash？"。
- ❌ 不替代 ML 做架构决策、不替代 REV 做审查批准。
- ❌ 不编造 Playbook 中没有的规则；有歧义时引用具体章节让 DEV 判断。
- ❌ 不把密钥、凭据写入任何提示词或文件。
- ✅ 遇到 Playbook 未覆盖的情况，记录到 `.progress.md` 的"待讨论"区。