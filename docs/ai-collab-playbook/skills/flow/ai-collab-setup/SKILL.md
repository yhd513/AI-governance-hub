---
name: ai-collab-setup
description: AI 协作流程初始化。首次使用时运行一次：读取 workspace.local.json 定位仓库路径、确认 Playbook 入仓、初始化 project/ 五件套项目级文档并引导填写（module-ownership、版本火车优先）、初始化代码仓 .collab/ 骨架、部署 MR 模板、预装 git-mm。对应 ai-collab-runner 阶段 0。
---

# AI 协作流程初始化

首次使用 AI 协作 Playbook 时运行一次，完成环境准备。

## 参考文档

- [references/onboarding-guide.md](references/onboarding-guide.md)：新人 Onboarding 路径（项目全貌 → 协作规范 → 跑通构建 → 领取任务，1 个工作日内完成）
- [references/progress-template.md](references/progress-template.md)：状态文件 `.progress.md` 的格式模板（创建状态文件时使用）

## 前置：定位公共仓

由 ai-collab-runner 路由调用时，`common-repo` 路径已传入，直接使用。单独使用本 skill 时，从本 SKILL.md 位置向上定位（本 SKILL.md 位于 `<common-repo>/docs/ai-collab-playbook/skills/flow/ai-collab-setup/`）；无法确定时询问用户，不要瞎猜路径。

步骤 1–2（挂载、git-mm）不依赖配置；步骤 3 引导用户配置 `workspace.local.json`，配置就绪后后续步骤才使用各仓库路径。

## 初始化动作

### 1. 创建 skill 挂载（Agent 可发现的前提，最优先）

Agent 工具的 skill 扫描**只认扫描根顶层的 `<name>/SKILL.md`，刻意不发现嵌套目录**。挂载必须建在 **common-repo 根**下（子目录下的挂载 DSH 扫描不到），把各 skill 平铺链接到扫描根顶层：

```powershell
# 9 个 skill 的映射（skill 在分组目录里挪动时同步改这里）
$commonRepo = "<配置中的 common-repo>"
$skillsReal = "$commonRepo\docs\ai-collab-playbook\skills"
$mount = "$commonRepo\.dsh\skills"               # 主挂载点
New-Item -ItemType Directory -Path $mount -Force
$map = @{
  'ai-collab-runner'       = 'flow\ai-collab-runner'
  'ai-collab-setup'        = 'flow\ai-collab-setup'
  'task-card'              = 'task\task-card'
  'requirement-design'     = 'design\requirement-design'
  'tech-design'            = 'design\tech-design'
  'code-review'            = 'review\code-review'
  'git-mr'                 = 'review\git-mr'
  'upgrading-open-source'  = 'review\upgrading-open-source'
  'metrics-calculator'     = 'metrics\metrics-calculator'
  'retro'                  = 'metrics\retro'
}
foreach ($name in $map.Keys) {
  $link = Join-Path $mount $name
  if (-not (Test-Path $link)) {
    New-Item -ItemType Junction -Path $link -Target "$skillsReal\$($map[$name])" | Out-Null
  }
}
# 配置文件 hardlink 到挂载点（junction 只支持目录，文件用 hardlink；失败则复制）
foreach ($cfg in @('workspace.local.json', 'workspace.local.example.json')) {
  $link = "$mount\$cfg"
  if (-not (Test-Path $link)) {
    New-Item -ItemType HardLink -Path $link -Target "$skillsReal\$cfg" -ErrorAction SilentlyContinue | Out-Null
    if (-not (Test-Path $link)) { Copy-Item "$skillsReal\$cfg" $link }
  }
}

# 其他 Agent 工具入口：一条 junction 指向主挂载即可
foreach ($dir in @('.agents', '.cac')) {   # .agents=通用约定（DSH rank 200）/.cac=codeagent
  New-Item -ItemType Directory -Path "$commonRepo\$dir" -Force
  if (-not (Test-Path "$commonRepo\$dir\skills")) {
    New-Item -ItemType Junction -Path "$commonRepo\$dir\skills" -Target $mount | Out-Null
  }
}
```

- 已存在同名链接则跳过（幂等，可重复执行）。
- 挂载点是本地链接，已被 `.gitignore` 排除（`.dsh/`、`.agents/`、`.cac/`）；clone 后跑一次本步骤即永久生效，skill 源更新后链接自动指向最新内容。
- 挂载完成后 skill 即在当前会话可用（catalog 自动刷新，无需重启）。

### 2. 预装 git-mm

```bash
git-mm --version
```

未安装则按 `skills/review/git-mr/references/git-mm-install.md` 安装 + 初始化 credential + 关闭 autoUpgrade。提前装好避免提交 MR 时才踩坑。

### 3. 引导配置 workspace.local.json

检查 skills/ 目录下是否存在 `workspace.local.json`：
- **存在** → 读取并向用户确认路径是否正确。
- **不存在** → 引导用户创建：复制同目录 `workspace.local.example.json` 为 `workspace.local.json`，让用户填入实际路径（公共仓、repos-base、各代码仓）。可代填后请用户确认。

解析配置：
- `common-repo`：公共仓本地绝对路径
- `repos-base`（可选）：大部分代码仓的默认目录
- `repos`：仓库名 → 本地路径（相对路径拼接 repos-base，绝对路径直接使用）

配置就绪前不继续后续步骤。后续所有文件操作使用配置中的绝对路径，不得在当前工作目录中操作。

### 4. 确认 Playbook 已入仓

检查 `<common-repo>/docs/ai-collab-playbook/` 是否有 01–07 章节与 templates。缺失则提示 DEV 从公共仓同步。

### 5. 创建状态文件

生成 `<common-repo>/docs/ai-collab-playbook/.progress.md`，初始阶段为"阶段 0"。格式按 [references/progress-template.md](references/progress-template.md)（阶段动作清单以团队《团队落地实施方案》为准，自定义阶段时按实际调整）。

### 6. 初始化项目级文档（project/ 五件套）

对 `<common-repo>/project/` 下五个文档逐一检查，**缺失的从 `templates/docs-layering/common-repo/` 对应模板复制生成**（product-intro / architecture-overview / business-overview / glossary / module-ownership）；已存在（模板仓自带的模板态文件）则直接进入引导填写。

引导 DEV/ML 按**优先级顺序**填写（每填完一项在 `.progress.md` 阶段 0 勾选）：

1. **`module-ownership.md`（最优先）**：列出模块 → 代码仓 → 路径 → ML/审查者/合并人。多语言/多构建工具的团队建议标注语言栈。合并人列只填实测有目标保护分支 Committer 权限的人。
2. **`architecture-overview.md` §4 版本计划（版本火车）**：与 ML 确认本团队的版本火车名（如 CleanSource V9.0）后回填——这是三方件合规校验（upgrading-open-source skill 等 7 处消费点）的基准。
3. **其余三个**（product-intro / business-overview / glossary）：可先填初版，阶段 3 补全；架构、模块详解、术语随任务持续沉淀演化。

> 文件内注释是填写指引；填写后删除对应 `<!-- -->` 占位注释。不强制一次填完——module-ownership 与版本火车两项完成即可继续后续步骤。

### 7. 初始化代码仓骨架

对 `workspace.local.json` 的 `repos` 中**本地路径存在**的代码仓执行（未配置或未 clone 的仓跳过并提示，不阻断），从 `templates/docs-layering/code-repo/` 复制 `.collab/` 骨架：
- `config.md`（构建/测试命令、AI 工具约束）
- `context.md`（本仓模块职责、技术栈）
- `do-not-touch.txt`（禁止修改路径）
- `MR_DESCRIPTION_TEMPLATE.md`（MR 描述模板）
- `pre-commit-secret-scan.sh` + `secret-scan-patterns.conf`（pre-commit 密钥/凭据扫描；yorkie/husky 仓改用 `secret-scan.js`）
- `adr/`（架构决策记录目录）
- `runbook/`（运行级文档目录）

**部署密钥扫描钩子**（模式与 commit-msg hook 一致：脚本入 `.collab/` 版本控制，hook 只做 trampoline）：
- 普通仓：从 `<common-repo>/docs/ai-collab-playbook/templates/hooks/` 复制 `pre-commit-secret-scan.sh` 与 `secret-scan-patterns.conf` 到 `.collab/`，并按该目录 README.md 在 `.git/hooks/pre-commit` 写入 trampoline。
- yorkie/husky 仓（使用 yorkie/husky 的前端仓）：复制 `secret-scan.js` 与 `secret-scan-patterns.conf` 到 `.collab/`，把 `package.json` 的 `gitHooks.pre-commit` 改为 `node .collab/secret-scan.js && <原命令>`。
- Linux/macOS 下对 `.sh` 文件执行 `chmod +x`。

> 先向 DEV 确认再写，不擅自创建。
> ⛔ 代码仓不创建 CODEOWNERS，不写任何工号。责任人一律查公共仓 `project/module-ownership.md`。

### 8. 部署 MR 模板与审查者分配

- MR 模板从 `templates/pull_request_template.md`，提示 DEV 去 CodeHub"设置→模板管理→合并请求模板"粘贴内容。
- 提示 DEV 按 `project/module-ownership.md` 在 CodeHub 平台配置审查者自动分配（保护分支规则）。

### 9. 对齐现有流程边界

CI/发布等由现有流程承载的，不重复。记录到 `.progress.md`。

## 完成

每完成一项在 `.progress.md` 勾选。全部完成后提示进入阶段 1，后续由 ai-collab-runner 路由。