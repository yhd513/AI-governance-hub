# ai-collab-runner Skill — AI 协作流程路由器

> 让 DEV 拉下文档仓 + 代码仓后，加载本 skill 即可按 Playbook 分阶段运转协作流程。
> 本 skill 是**路由器**：读配置、检测阶段、把指令路由到对应 skill。具体动作由各 skill 完成。

---

## 一、Skill 架构

AI 协作自管理由 **6 个 skill** 协作完成，按流程环节分 4 组，ai-collab-runner 是入口和路由器：

```
skills/
├── flow/                    # 流程编排
│   ├── ai-collab-runner/    # 路由器（入口，始终加载）
│   └── ai-collab-setup/     # 阶段0：初始化配置、预装git-mm、部署模板
├── task/                    # 任务管理
│   └── task-card/           # 任务卡创建+按月归档+冲突检测
├── review/                  # 审查与提交
│   ├── code-review/         # MR合规检查 + ADR自动识别
│   └── git-mr/              # CodeHub提交MR（git-mm review）
└── metrics/                 # 度量与复盘
    ├── metrics-calculator/  # 协作指标计算
    └── retro/               # 周复盘
```

| 分组 | skill | 职责 | 何时加载 |
|------|-------|------|---------|
| flow | `ai-collab-runner` | 读配置、检测阶段、路由指令 | 始终加载 |
| flow | `ai-collab-setup` | 初始化：配置+模板+预装git-mm | 首次"开始"/"初始化" |
| task | `task-card` | 任务卡创建+按月归档+冲突检测 | "新建任务"/"检查冲突" |
| review | `code-review` | MR合规检查+ADR识别 | "检查MR"/"检查ADR" |
| review | `git-mr` | git-mm review提交MR | "提交MR"（code-review通过后） |
| metrics | `metrics-calculator` | 4指标自动计算 | "采集指标" |
| metrics | `retro` | 5环节周复盘 | "周复盘" |

每个 skill 的参考文档放在自己的 `references/` 子目录（如 `code-review/references/review-alignment-checklist.md`），skill 自包含。

> 设计哲学参考 mattpocock-skills：**一个 skill 只做一件事，通过 Skill tool 互相编排**。ai-collab-runner 只路由不实现，避免上下文浪费。

---

## 二、安装方式

### 方式 A：随 Playbook 入仓（推荐）

所有 skill 随 `ai-collab-playbook/skills/` 放入公共仓（分组结构见上方架构图）。

DEV 拉下公共仓后，在 codeagent/dsh 中加载 `ai-collab-runner` skill 即可。其余 skill 由 ai-collab-runner 按需通过 Skill tool 调用。

### 方式 B：放入团队 skill 仓

把 `skills/` 目录提交到团队的 skill 仓，所有通过 codeagent 加载该 skill 仓的人都能用。

---

## 三、DEV 使用流程

### 前置配置（首次使用必做）

1. 拉下公共文档仓 + 自己负责的代码仓。
2. **以 common-repo 目录为工作区创建 Agent 会话**（DSH：新建会话时工作区选 common-repo 路径；命令行：`cd <common-repo路径>` 后启动）。
3. 对 Agent 说「**初始化**」。首次会话 skill 尚未挂载、catalog 里没有 ai-collab 系列——这正常。Agent 收到「初始化」后读取 `docs/ai-collab-playbook/skills/flow/ai-collab-setup/SKILL.md` 按文件执行；若它不清楚如何执行，发送：
   ```
   读取 docs/ai-collab-playbook/skills/flow/ai-collab-setup/SKILL.md，
   按其步骤执行初始化。
   ```
   挂载建好后 skill 在当前会话即生效，无需重启。需要你确认的环节 Agent 会主动询问。
4. 初始化完成后，后续会话直接说「开始」，ai-collab-runner 检测阶段并路由。

> ⚠️ **工作区必须是 common-repo 目录**：skill 挂载建在 common-repo 根的 `.dsh/skills/` 下，工作区对了 skill 才可见。`docs/` 下的规范文档是参考资料不是操作对象（ai-collab-runner 步骤 0 有明确忽略规则），Agent 的操作对象是 `tasks/`、`project/` 和各代码仓。
>
> ⚠️ 如果没有 `workspace.local.json`，Agent 不知道文件该放哪里，会在错误的位置（如 default-workspace）创建文件。

### 首次使用（阶段 0）

1. ai-collab-runner 读取 `workspace.local.json`（skills/ 目录或工程目录挂载点）→ 定位公共仓与各代码仓路径。
2. ai-collab-runner 检测到无 `.progress.md` → 调用 `ai-collab-setup` skill。
3. ai-collab-setup 引导你完成：确认角色映射、初始化代码仓骨架、部署 MR 模板、预装 git-mm。
4. ai-collab-setup 生成 `.progress.md` 状态文件。
5. 按引导完成阶段 0 全部动作 → 提示进入阶段 1。

### 日常使用（阶段 1 起）

加载 ai-collab-runner 后，用自然语言驱动，它会路由到对应 skill：

| 你说 | ai-collab-runner 路由到 | 该 skill 做 |
|------|------------------------|------------|
| 「新建任务」 | `task-card` | 按模板生成任务卡到 `tasks/YYYY-MM/`，必问需求上下文三块 |
| 「检查冲突」 | `task-card` | 查任务卡改动范围 + module-ownership，识别撞车风险 |
| 「需求设计」 | `requirement-design` | 分轮拷问澄清需求，产出用户故事全覆盖的需求文档（默认跳过，点名触发） |
| 「技术方案」 | `tech-design` | 深模块/seam 设计，产出技术方案，关键决策自动归档 ADR（默认跳过，点名触发） |
| 「检查 MR」 | `code-review` | 全量合规检查（分支+前缀+AI声明+自检+AI代码+架构+新增三方件合规）+ ADR自动识别 |
| 「检查 ADR」 | `code-review` | 扫描近期改动识别未归档的架构决策 |
| 「校验三方件」 | `upgrading-open-source` | 校验新引入三方件是否在版本计划内（版本火车名取 `project/architecture-overview.md` §4 版本计划） |
| 「升级开源组件」 | `upgrading-open-source` | 开源组件升级全流程（依赖扫描→推荐→升级→报告），支持 Java/Maven、Gradle、NPM、Python、C++ |
| 「提交 MR」 | `code-review` → `git-mr` | 先合规检查，通过后调 git-mr 提交 |
| 「采集指标」 | `metrics-calculator` | 贴 MR 数据自动算 4 指标 |
| 「周复盘」 | `retro` | 5 环节复盘，结果写入 .progress.md |
| 「当前状态」 | （不调 skill） | 读 .progress.md 报告阶段、进度、下一步 |

> **ADR 自动识别**：code-review skill 在检查 MR 时会自动检测架构决策（引入依赖、接口变更等），命中时主动确认是否归档——不靠人自觉。

### 切换阶段

- 每个「验证信号」达标后，对 Agent 说「阶段验证」，它会核对并推进。
- Agent 不主动跳过阶段；如需跳过，说明理由，记录到 `.progress.md`。

---

## 四、典型工作流

```
开始（ai-collab-runner → ai-collab-setup）
  ↓
新建任务（task-card）→ 开发 → 检查MR（code-review + ADR识别）
  ↓                                        ↓ 通过
  ↓                                  提交MR（git-mr）
  ↓
周复盘：采集指标（metrics-calculator）→ 复盘（retro）
```

---

## 五、状态文件 `.progress.md`

流程的所有进度都记录在 `docs/ai-collab-playbook/.progress.md`，这是所有 skill 的"记忆"：

- 当前阶段 + 各阶段动作勾选状态
- 验证信号记录表（当前值 vs 目标）
- 指标记录区（阶段 4 起持续）
- 周复盘记录
- ADR 识别记录
- 跳过记录 / 待讨论

**这个文件必须随公共仓版本管理**，它是团队流程进度的唯一权威。多人协作时，各自 Agent 读同一份 `.progress.md`。

---

## 六、与 Playbook 的关系

| skill | 对应 Playbook 章节 | 对应实施方案阶段 |
|-------|-------------------|----------------|
| ai-collab-setup | 01 角色、06 §1 文档分层 | 阶段 0 准备 |
| task-card | 02 任务分解 §2/§7 | 阶段 1 |
| code-review | 04 提交、05 审查 | 阶段 1-4 |
| git-mr | 04 §0/§1/§3 | 阶段 1-4 |
| metrics-calculator | 07 §1/§2 | 阶段 4 |
| retro | 07 §3 | 阶段 4 |

> Skill 是 Playbook 的"执行器"——Playbook 定义规则，Skill 让规则自动运转。规范变更时改 Playbook，Skill 行为随之更新（Skill 引用章节号，不复制规则）。

---

## 七、如何适配你的团队

本 skill 体系是通用的，不预设项目、技术栈、团队规模。适配方式：

- **项目特定信息从文件读取**：模块归属读 `project/module-ownership.md`，技术栈/构建命令读 `.collab/config.md`，业务背景读 `.collab/context.md`。
- **阶段顺序可调**：团队调整《团队落地实施方案》的阶段顺序后，`.progress.md` 按实际结构生成，skill 以它为准。
- **commit 前缀可定制**：默认用 Playbook 04 §1.1 的正则；团队自定义后写入 `.collab/config.md`，code-review skill 以配置为准。

---

## 八、限制与边界

- 所有 skill 引导和检查，但**不替代 ML 拍板、不替代 REV 批准**。
- 不擅自合并/推送/创建文件，涉及写操作先确认。
- 不调用 git-mm / `git mr` 命令，MR 提交交给 `git-mr` skill。
- 不在配置指定的仓库之外创建文件：公共仓文件落在 `common-repo` 路径，代码仓文件落在 `repos` 对应路径；工作区已是 common-repo 时公共仓文件可用相对路径，否则一律绝对路径。绝不在无关目录（如 default-workspace）创建文件。
- 不编造 Playbook 没有的规则；有歧义引用具体章节让 DEV 判断。
- 遇到 Playbook 未覆盖的情况，记录到 `.progress.md`「待讨论」区。