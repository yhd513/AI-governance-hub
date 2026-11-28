# 文档分层模板（打样）

> 对应 Playbook 06 §1 文档分层。本目录给出**公共仓 + 代码仓**的完整骨架，让团队一眼看清"什么文档放哪、谁维护、模板从哪抄"。
> 目标：不再零碎拼凑——按本骨架初始化两个仓库，即可覆盖项目级 / 任务级 / 模块级 / 决策级 / 运行级全部内容。

---

## 一、全貌目录树

### 公共仓（团队共享，所有模块可见）

```
common-repo/                       # 公共文档仓，所有模块共享
├── README.md                      # 公共仓入口：本仓用途、目录说明、维护规则
├── architecture-overview.md       # 【项目级】架构总览、模块全景、依赖关系
├── glossary.md                    # 【项目级】术语表（业务名词、缩写）
├── module-ownership.md            # 【项目级】模块归属与责任人映射（支撑 06 §1.1 通知机制）
└── tasks/                         # 【任务级】任务卡（或对接 Issue/MR 系统）
    └── 任务卡模板.md               #     任务卡模板（主模板；CodeHub Issue 副本复用 ../../issue_template.md）
```

> MR 描述模板属任务级，复用上级目录 `pull_request_template.md`，放入各代码仓的 MR 模板位置即可。

### 代码仓（每个代码仓一份，与代码强绑定）

```
your-code-repo/
├── <module>/README.md             # 【模块级】模块设计、接口、依赖（每模块一份）
├── docs/
│   ├── adr/                       # 【决策级】架构决策记录
│   │   ├── README.md              #        ADR 索引（复用 ../../adr-template.md）
│   │   └── ADR-001-xxx.md
│   └── runbook/                   # 【运行级】故障手册、操作记录
│       ├── INDEX.md               #        保留摘要索引（见 06 §1.2）
│       └── 2026-08-xxx-排查.md
└── .ai/                           # Agent 配置（见 03 §3，复用 ../../ai-agent-config.example.md）
    ├── config.md
    ├── context.md
    ├── do-not-touch.txt
    └── prompts/
```

---

## 二、每层职责与维护责任

| 层级 | 存放 | 维护责任 | 模板来源 |
|------|------|---------|---------|
| 项目级：架构总览 | 公共仓 `project/architecture-overview.md` | ML 共同维护，每次大版本同步 | `common-repo/project/architecture-overview.md` |
| 项目级：术语表 | 公共仓 `project/glossary.md` | ML 维护 | `common-repo/project/glossary.md` |
| 项目级：模块归属映射 | 公共仓 `project/module-ownership.md` | ML 维护，模块/责任人变更即更新 | `common-repo/project/module-ownership.md` |
| 任务级：任务卡 | 公共仓 `tasks/` 或 Issue 系统 | 任务认领者（DEV）维护，ML 监督 | 上级 `issue_template.md` |
| 任务级：MR 描述 | 各代码仓 `.collab/MR_DESCRIPTION_TEMPLATE.md`（参考）+ CodeHub 平台模板配置 | 提交者维护 | 上级 `pull_request_template.md` |
| 模块级 | 代码仓 `<module>/README.md` | 模块所属 DEV 维护，ML 把关 | `code-repo/module-README.md` |
| 决策级：ADR | 代码仓 `.collab/adr/` | 相关 ML 决策并维护 | 上级 `adr-template.md` |
| 运行级：runbook | 代码仓 `.collab/runbook/` | 相关 DEV/ML 事故后补充；定期清理 | `code-repo/.collab/runbook/README.md` |
| Agent 配置 | 代码仓 `.collab/` | ML 管理 | 上级 `ai-agent-config.example.md` |

> 分仓原则：跨模块、跨人共享的（项目级/任务级）集中放公共仓，避免多处不一致；与代码强绑定、随代码演进的（模块级/决策级/运行级/Agent 配置）放代码仓就近维护。

---

## 三、与 06 §1.1 通知机制的关系

`module-ownership.md` 是"改动 → 责任人 → 通知检视"闭环的权威数据源：

1. AI 提交 MR → 按改动路径识别涉及模块。
2. 查公共仓 `module-ownership.md`（责任人与工号的唯一存储处，代码仓不存）得出责任人/审查者。
3. 通知对应责任人检视。

> 因此 `module-ownership.md` 必须随模块拆分、责任人调整及时更新，否则通知机制会失准。

---

## 四、落地步骤

1. **建公共仓**：复制 `common-repo/` 全部文件，填入项目实际架构、术语、模块归属。
2. **每个代码仓初始化**：复制 `code-repo/` 对应文件到代码仓根；ADR / runbook / `.ai/` 按需创建。
3. **复用上级模板**：ADR、任务卡、MR、AI 配置直接用 `templates/` 下现成模板，本骨架不再重复。审查者映射不用 CODEOWNERS——查公共仓 `module-ownership.md`。
4. **约定维护节奏**：项目级随大版本同步；模块级随模块变更；运行级每季度清理（见 06 §1.2）。