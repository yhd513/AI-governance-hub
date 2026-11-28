# git-mr 使用指南

使用 git-mm 在 CodeHub 创建 Merge Request。

## 前置要求

> **必须先安装 git-mm**：git-mr 依赖 git-mm 工具，请先参考 [git-mm 安装指南](references/git-mm-install.md) 完成安装 + credential 初始化。
> ai-collab-runner 阶段 0 初始化时会预装 git-mm，正常使用时已就绪。

## 优势

- 不依赖 CodeHub MCP 服务
- 通过 `git-mm review` 命令创建 MR
- 评审人/合并人从 `project/module-ownership.md` 自动读取，不硬编码
- 复用 git credential manager 凭据，无需重复输入账号密码

## 关键约束

> ⚠️ 实际命令是 `git-mm review`（或 `git mm review`），**没有 `git mr` 这个命令**。
> git-mm 仅支持在 git bash 中执行。所有命令需通过 bash 运行：
> ```bash
> # PowerShell 中调用 bash
> & "D:\javaSoftWare\Git\bin\bash.exe" -lc 'export PATH="$HOME/.bin:$PATH"; git-mm review ...'
> ```

## 前置检查

### 1. 读取 workspace.local.json

获取 `common-repo` 路径（读 `project/module-ownership.md`）和当前代码仓路径。

### 2. 检查 git-mm 是否安装

```bash
git-mm --version
```

未安装则参考 [git-mm 安装指南](references/git-mm-install.md)。

### 3. 检查代码状态

```bash
git status
git log -3 --oneline
```

如有未提交代码，先 commit（按 Playbook 04 规范，待用户确认后提交）。

### 4. 确保 upstream remote 存在

```bash
git remote -v
# 没有 upstream 则添加（URL 从 module-ownership.md 读取）
git remote add upstream <主库URL>
git fetch upstream
```

## 评审人/合并人来源

**从 `<common-repo>/project/module-ownership.md` 读取，不使用 config.json 里的占位工号**：

| 参数 | 来源 |
|------|------|
| `-R` 评审人 | module-ownership.md → 当前仓行 → "默认审查者"列 |
| `-A` 合并人 | module-ownership.md → 当前仓行 → "合并人"列（该列只填实测有目标保护分支 Committer 权限的人，不能默认填 ML 第一个） |

## 创建 MR

### 标题和描述（UTF-8 文件传递，避免乱码）

> ⚠️ 中文标题/描述**不要通过命令行参数传递**（PowerShell GBK → bash UTF-8 会乱码）。写入 UTF-8 临时文件，bash 中 `cat` 读取：

```powershell
# PowerShell 写入 UTF-8 文件（不带 BOM）
[System.IO.File]::WriteAllText("$env:TEMP\mr_title.txt", $title, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText("$env:TEMP\mr_desc.txt", $desc, [System.Text.UTF8Encoding]::new($false))
```

```bash
# bash 中读取
TITLE=$(cat /c/Users/.../AppData/Local/Temp/mr_title.txt)
DESC=$(cat /c/Users/.../AppData/Local/Temp/mr_desc.txt)
```

### 执行命令

**个人仓 → 主库**（个人 fork → 主库 MR 场景）：

```bash
git-mm --single review -f \
  -u <主库URL> \
  -T "$TITLE" \
  -D "$DESC" \
  -R <审查者工号,逗号分隔> \
  -A <合并人工号> \
  --dest <目标分支>
```

**主库直接创建**：

```bash
git-mm --single review -f \
  -T "$TITLE" \
  -D "$DESC" \
  -R <审查者工号,逗号分隔> \
  -A <合并人工号> \
  --dest <目标分支>
```

## 认证（复用 git 凭据）

```bash
# 验证凭据可用（应返回 username/password，无需手动输入）
echo "url=https://<codehub域名>" | git credential fill
```

git-mm 会复用 git 的 credential helper。只要 `git credential fill` 成功，`git-mm review` 不需要手动输入账号密码。

## 参数说明

| 参数 | 简写 | 说明 |
|------|------|------|
| --single | | 单仓库模式（非 manifest） |
| --upstream | -u | 主库地址（个人仓创建 MR 时使用） |
| --title | -T | MR 标题（UTF-8 文件传递，避免乱码） |
| --description | -D | MR 描述（UTF-8 文件传递，避免乱码） |
| --reviewers | -R | 评审人（从 module-ownership.md 读取，逗号分隔） |
| --assignees | -A | 合并人（从 module-ownership.md 读取） |
| --dest | | 目标分支（默认 master） |
| --force | -f | 强制上传 |

## 常见问题

### Q1: `git: 'mr' is not a git command`

**原因**：命令是 `git-mm review`，不是 `git mr`。

**解决**：使用 `git-mm --single review -f ...`。

### Q2: `.git-mm` 目录权限问题（Access is denied）

```bash
# 修复 ACL
icacls "%USERPROFILE%\.git-mm" /grant "BUILTIN\Users:(OI)(CI)F" /T
# 或用 junction 绕过
cmd /c mklink /J "%USERPROFILE%\.git-mm" "%TEMP%\gmmhome\.git-mm"
```

### Q3: `remote tracking branch "refs/remotes/upstream/master" does not exist`

缺少 upstream remote：
```bash
git remote add upstream <主库URL>  # 从 module-ownership.md 读取
git fetch upstream
```

### Q4: MR 标题中文乱码

标题/描述通过命令行传递时编码丢失。**写入 UTF-8 临时文件，bash 中 cat 读取**（见上方"标题和描述"段）。

如果创建后标题仍乱码，用 CodeHub API 修正（见 SKILL.md Q6）。

### Q5: 要求手动输入账号密码

优先用 `git credential fill` 验证凭据。git-mm 复用 git credential helper，无需手动输入。如果 credential helper 未配置，确认 `.gitconfig` 中有 `[credential] helper = manager`（Windows）。

### Q6: git-mm 预检查卡住（autoUpgrade）

```bash
git-mm config --add mm.autoUpgrade no
```

详细错误：`git-mm --single review -vv ...`