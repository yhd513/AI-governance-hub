# common-repo — AI 协作公共文档仓（通用模板）

> **解决什么问题**：AI 深度介入开发后的多人协作痛点，按流程环节分组：
>
> | 环节 | 痛点 | 本仓机制 |
> |------|------|---------|
> | **需求与任务** | 一句话需求直接开干、做出来不是想要的；并行任务撞车；Agent 越权乱改（自动 push / 乱建分支 / 动禁区文件） | 分轮拷问澄清需求，用户故事全覆盖；任务卡需求上下文三块 + 目录级责任人冲突前置检查；执行约束注入任务卡 |
> | **设计** | 技术方案随会话消失；AI 重复造轮子、到处复制浅接口；团队术语混乱 | 技术方案与任务卡同目录三件套；ADR 事前归档 + 事后识别双保险；深模块/seam 设计原则；术语表随设计即时更新 |
> | **质量与合规** | AI 生成代码的责任与质量无人把关；三方件引入失控（版本计划外组件悄悄进仓）；开源升级与 CVE 漏洞无人管 | 全量合规检查 + MR 强制 AI 协作声明（责任可追溯）；新增依赖版本火车必检；依赖扫描→推荐→升级→漏洞修复全流程 |
> | **流程执行** | 协作规范写了没人照做；MR 提交繁琐易错（评审人找错、合并人无权限卡住）；模块责任映射关系找不到人 | 规范内化进 skill，自然语言驱动自动执行，人只拍板；评审人两级路由 + 合并人权限预检 + 实测教训回写 skill；责任人唯一映射表（仓级 + 目录级） |
> | **度量改进** | 协作健康度靠感觉说不清；复盘走过场、改进无追踪 | 4 指标量化（MR 生命周期/回滚率/AI 协作占比/告警引入率）；结构化复盘写入进度文件、验证信号驱动阶段推进 |
> | **知识沉淀与自演化** | 新人上手成本高、知识散落各处靠口口相传；业务需求与技术架构知识随会话蒸发；人员变动时功能交接困难（接手人不知道这功能为什么这么做） | 五层知识分层，每层有位置和责任人；**业务需求与技术架构随任务持续沉淀演化**——需求文档/技术方案/ADR/术语表每做一次任务就厚一分，越用越全，不靠人自觉补文档；功能按任务目录归档（为什么做/怎么设计/改过什么），交接=接手人顺着目录读，不靠前任口述 |
>
> 一句话：Playbook 定义规则，skill 体系让规则由 Agent 自动执行——加载即用，人只做判断和拍板；知识集中一处并随流程自演化，新人跟着引导走即可。
>
> **包含什么**：AI 协作 Playbook（01–07 章协作规范）+ 自管理 skill 体系（10 个 skill 覆盖 需求设计 / 技术方案 / 任务卡 / MR 审查 / 提交 / 三方件合规 / 指标 / 复盘）+ 项目级知识库模板（架构 / 业务 / 术语 / 模块归属，新人第一站）+ 任务卡中心（按月归档）。
>
> **本仓是通用模板仓**：新项目整体复制本仓作为自己的公共文档仓 → 对 Agent 说「初始化」→ Agent 引导填写 `project/` 项目级文档后即为本项目专属公共仓。MR 平台以 CodeHub 为默认适配（git-mm），版本火车以 CleanSource 为默认适配；技术栈、团队规模、仓库数量均不限定。
>
> 维护规则见 [文档分层模板](./docs/ai-collab-playbook/templates/docs-layering/README.md) 与 Playbook [06 文档与知识管理](./docs/ai-collab-playbook/06-docs-knowledge.md) §1。新人上手直接看下方 [🚀 快速开始](#-快速开始新人-5-分钟上手)。

## 🚀 快速开始（新人 5 分钟上手）

> 目标：拉仓库 → 打开 Agent → 说「初始化」。之后所有协作流程（任务卡、MR 审查、提交、复盘）用自然语言驱动，不需要记规范细节。

### 第 0 步（仅首次建仓时）：以本模板为基础建公共仓

新项目首次使用时，由 ML 复制本模板仓为本项目公共仓（`<你的项目>-common-repo`），push 到团队代码托管平台；已有公共仓的团队跳过本步。

### 第 1 步：拉仓库

```bash
git clone <common-repo-url>        # 本仓（或复制模板仓得到的项目公共仓）
git clone <你负责的代码仓-url>      # 你负责的代码仓
```

### 第 2 步：以本仓目录为工作区创建 Agent 会话

- **DSH**：新建会话时，工作区（workspace）选择本仓目录（common-repo 路径）。
- **codeagent 等命令行工具**：`cd <common-repo路径>` 后启动。

> ⚠️ **工作区必须是 common-repo 目录**：skill 挂载建在本仓根下（`.dsh/skills/`、`.agents/skills/`、`.cac/skills/`），工作区对了 skill 才可见。`docs/` 下的规范文档是参考资料不是操作对象，Agent 的操作对象是 `tasks/`、`project/` 和各代码仓。

### 第 3 步：对 Agent 说「初始化」

首次初始化由 Agent 按 [ai-collab-setup skill](./docs/ai-collab-playbook/skills/flow/ai-collab-setup/SKILL.md) 自动执行（skill 挂载、git-mm 预装、配置引导、`project/` 项目级文档生成与填写引导等），需要你确认的环节它会主动询问。

> 若 Agent 未加载 skill 且不清楚如何执行，把这段话发给它：
>
> ```
> 读取 docs/ai-collab-playbook/skills/flow/ai-collab-setup/SKILL.md，
> 按其步骤执行初始化。
> ```

### 之后日常使用

对 Agent 说自然语言即可，它自动路由到对应能力：

| 你说 | Agent 做 |
|------|---------|
| 「新建任务」 | 按模板生成任务卡到 `tasks/本月/任务名/`，必问背景/涉及模块/依赖冲突三块（防撞车） |
| 「检查冲突」 | 对照在途任务卡 + 模块归属，识别撞车风险 |
| 「需求设计」 | 分轮拷问澄清需求，产出用户故事全覆盖的需求文档（任务卡之后、开发之前；默认跳过，点名触发） |
| 「技术方案」 | 深模块/seam 设计，产出技术方案，关键决策自动归档 ADR（默认跳过，点名触发） |
| 「检查 MR」 | 全量合规检查（分支/commit 前缀/AI 声明/AI 代码/架构一致性/**新增三方件合规**）+ 架构决策自动识别 |
| 「校验三方件」 | 校验新引入三方件是否在版本计划内（版本火车名取 [`project/architecture-overview.md`](./project/architecture-overview.md) §4 版本计划） |
| 「升级开源组件」 | 开源组件升级全流程：依赖扫描 → 火车内推荐版本 → 升级 → 报告 |
| 「提交 MR」 | 合规检查通过后自动创建 CodeHub MR，评审人自动按模块归属匹配 |
| 「采集指标」 | 贴 MR 数据，自动算 4 个协作健康度指标 |
| 「周复盘」 | 引导 5 环节复盘，结果写入流程进度文件 |
| 「当前状态」 | 报告流程阶段、进度、下一步 |

> 完整能力说明见 [ai-collab-runner skill](./docs/ai-collab-playbook/skills/flow/ai-collab-runner/README.md)；规范依据见 [AI 协作 Playbook](./docs/ai-collab-playbook/README.md)。

---

## 本仓结构

```
common-repo/
├── README.md                       ← 本文件
├── .gitignore                      ← 排除 workspace.local.json（任意层级）
├── project/                        ← 项目级文档（项目是什么；模板态，初始化时填写）
├── docs/                           ← 规范（AI 协作 Playbook + skills）
└── tasks/                          ← 任务级（任务卡，按月归档）
```

> 流程指引已并入各 skill 的 `references/` 子目录（如审查清单在 code-review、复盘模板在 retro），skill 自包含，不再单设 guides/ 目录。

## 本地配置（详细说明）

`workspace.local.example.json` 与 `workspace.local.json` 在 `docs/ai-collab-playbook/skills/` 目录下——**与 skill 体系同址**，Agent 从任一 SKILL.md 向上 2 级即可找到，无需查找。

- **版本控制**：`workspace.local.json` 不入库（每人路径不同），已被 `.gitignore` 排除；`workspace.local.example.json` 入库作为模板。
- **创建时机**：首次说「初始化」时由 Agent 引导创建（代填路径、用户确认）；无需手动编辑。
- **读取时机**：所有 skill 启动时第一步读取此文件，定位公共仓与各代码仓的本地路径。未配置时 Agent 不知道文件该放哪里，可能在错误位置创建文件。
- **工作区约定**：与 Agent 对话时，工作区（当前工作目录）应设为本仓（common-repo）目录——skill 挂载建在本仓根下（`.dsh/skills/` 等），工作区对了 skill 才可见；`docs/` 规范文档是参考资料不是操作对象。
- **路径解析**：`repos-base` 是大部分代码仓的默认目录，`repos` 里只写仓库名即可自动拼接（如 `<repo-a>` → `<repos-base>/<repo-a>`）；个别不在默认目录的写绝对路径。无 `repos-base` 时 `repos` 中必须写绝对路径。
- **按需配置**：`repos` 允许只配置自己关注的仓（可为空），不要求配全。未配置或未 clone 的仓，Agent 用到时提示并跳过相关操作，不阻断其他流程。
- **cleansource-train（已废弃）**：版本火车名是团队级事实，已移至 [`project/architecture-overview.md`](./project/architecture-overview.md) §4 统一维护；本地配置不再需要此字段，旧文件里残留的可删除。
- **新增代码仓**：在 `repos` 中追加一行即可。

## 本仓内容

### project/ — 项目级文档（模板态，初始化时填写）

| 文件 | 用途 |
|------|------|
| [product-intro.md](./project/product-intro.md) | 产品介绍：定位、版本、核心能力模块 |
| [architecture-overview.md](./project/architecture-overview.md) | 架构总览、模块全景、调用关系、技术栈、**§4 版本计划（版本火车）** |
| [business-overview.md](./project/business-overview.md) | 业务全貌：模块详解、模块间关联、历史用例索引 |
| [glossary.md](./project/glossary.md) | 业务名词与缩写术语表 |
| [module-ownership.md](./project/module-ownership.md) | 模块归属与责任人映射（通知机制的权威源） |

### docs/ — 规范

| 文件 | 用途 |
|------|------|
| `ai-collab-playbook/` | AI 协作 Playbook（01–07）+ 团队落地方案模板 + 模板 |
| `ai-collab-playbook/skills/flow/` | 流程编排：ai-collab-runner（路由器）/ ai-collab-setup（初始化） |
| `ai-collab-playbook/skills/task/` | 任务管理：task-card（任务卡+冲突检测） |
| `ai-collab-playbook/skills/review/` | 审查与提交：code-review（MR合规+ADR）/ git-mr（提交MR）/ upgrading-open-source（开源升级） |
| `ai-collab-playbook/skills/metrics/` | 度量与复盘：metrics-calculator（指标计算）/ retro（周复盘） |

各 skill 的参考文档在自己目录的 `references/` 下（如 onboarding 路径、审查清单、复盘模板）。

### tasks/ — 任务级

| 内容 | 用途 |
|------|------|
| `任务卡模板.md` | 任务卡模板 |
| `需求冲突前置识别表.md` | 每迭代 ML 填写：在途需求映射、冲突识别、行为变更点 |
| `YYYY-MM/` | 按月归档的任务卡 |

## 维护纪律

- 项目级文档（`project/`）由 ML 共同维护，每次大版本同步一次。
- 任何模块拆分、责任人调整、架构变更，**必须同步更新 `project/` 对应文档**，否则通知机制与新人 onboarding 会失准。
- skill 及其 `references/` 参考文档随 Playbook 阶段演进，修改走 MR。
- 任务级内容（`tasks/`）随任务生命周期维护，任务关闭即归档（留在原月度目录）。
- Playbook（`docs/ai-collab-playbook/`）随仓库版本演进，改规范走 MR。