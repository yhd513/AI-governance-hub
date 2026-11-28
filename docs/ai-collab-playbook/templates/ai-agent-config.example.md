# AI Agent 项目级配置示例

> 复制到仓库根 `.collab/config.md` 并按项目修改。该文件纳入版本控制，变更走 MR。
> 配套文件：`.collab/context.md`（项目背景）、`.collab/do-not-touch.txt`（禁止修改路径）、`.collab/prompts/`（共享提示词）。

## 1. Agent 行为约束

### 1.1 允许修改的目录
- `src/**`
- `tests/**`
- `docs/**`

### 1.2 禁止修改的目录（详见 `do-not-touch.txt`）
- CI/流水线配置（CodeHub 流水线变更需人工）
- `infra/prod/**`（生产环境配置）
- `.collab/adr/**`（ADR 由人决策）
- 任何 `*.lock`、`*.pb.go` 等自动生成文件

### 1.3 操作限制
- 不得未经 MR 流程直接推送/合并代码到共同分支。
- 在共同分支上工作，改动通过 MR 提交审查。
- 不得自行合并 MR。
- 不得安装未在白名单中的依赖。

## 2. 依赖白名单

允许 Agent 引入的依赖须满足以下任一条件：
- 已在 `package.json` / `go.mod` / 等依赖清单中
- 在 MR 中显式声明并经 ML 批准

禁止引入：
- GPL/AGPL 等强传染性许可证（若项目为非开源）
- 已知有未修复高危漏洞的包

## 3. 必须遵守的规范

- 编码规范：`docs/coding-standards.md`
- 提交规范：见 Playbook 04
- 测试要求：新增/修改代码须配套测试

## 4. 构建与测试命令

```bash
# 安装依赖
<pkg-manager> install

# 运行单元测试
<pkg-manager> test

# lint
<pkg-manager> run lint

# 构建
<pkg-manager> run build
```

## 5. 产物交接要求

Agent 完成任务后，MR 描述必须包含：
1. 任务 ID 与目标
2. 核心改动摘要（非 diff 复述）
3. 关键提示词（用于复现与改进）
4. 探索过但放弃的方案（如有）
5. 已运行的验证命令与结果

## 6. 上下文文档

见 `.collab/context.md`，包含：项目定位、模块职责、术语表、架构约束、已知坑。
Agent 每次会话开始应读取该文件作为稳定上下文。

## 7. 失败处理

- 构建失败 / 测试不过：不提交 MR，在任务卡记录失败原因。
- 验收标准无法满足：标记任务阻塞，@ 认领该 Agent 产物的 DEV 跟进。
- 误改禁止目录：revert 改动并在任务卡记录，调整 `do-not-touch.txt` 覆盖度。