# git-mm 安装指南

git-mm 是华为 CodeHub 的多仓库装配与集中式工作流 git 插件。

## 安装方式

### Windows (git bash)

```bash
source <(curl -k https://cmc-szver-artifactory.cmc.tools.huawei.com/artifactory/cmc-software-release/CodeHub/git-mm/0.0/git-mm-install.sh) 3.4.0
```

### Linux

```bash
source <(curl -k https://cmc-szver-artifactory.cmc.tools.huawei.com/artifactory/cmc-software-release/CodeHub/git-mm/0.0/git-mm-install.sh) 3.4.0
```

## 安装后初始化

### 1. 验证安装

```bash
git-mm --version
```

### 2. 关闭自动更新检查（避免预检查卡住）

```bash
git-mm config --add mm.autoUpgrade no
```

### 3. 初始化 credential

```bash
git-mm -y credential install
```

> 如果 credential install 报 `Access is denied`，是 `~/.git-mm/` 目录权限问题。解决：
> ```bash
> # 修复 ACL
> icacls "%USERPROFILE%\.git-mm" /grant "BUILTIN\Users:(OI)(CI)F" /T
> # 或用 junction 绕过
> cmd /c mklink /J "%USERPROFILE%\.git-mm" "%TEMP%\gmmhome\.git-mm"
> ```
> 然后重试 `git-mm -y credential install`。

### 4. 验证 credential

```bash
# 应能从 git credential manager 取到凭据，无需手动输入
echo "url=https://szv-y.codehub.huawei.com" | git credential fill
```

> git-mm 会复用 git 的 credential helper（Windows: manager，Linux: store）。只要 `git credential fill` 能返回 username/password，git-mm review 就不需要手动输入账号密码。

## 手动安装

如果自动安装失败，可通过手动下载安装：
https://his.huawei.com/csop/index.html#/ToolInfo?samType=his&toolId=1615250775275995136

## 问题咨询

http://12345.huawei.com/12345/index.do?appId=M025180