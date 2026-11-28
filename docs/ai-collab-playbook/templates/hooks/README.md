# pre-commit 密钥/凭据扫描

> 目的：把 Playbook 05 §4.1 必检项"无硬编码密钥/凭据"从人审提前到提交时自动拦截。
> AI 把示例/占位凭据直接写进代码是高频事故（Playbook 01 §4），本钩子在 pre-commit 阶段阻断，避免带着密钥进 MR/主干。

## 文件与单一规则源

| 文件 | 用途 |
|------|------|
| `secret-scan-patterns.conf` | **唯一规则源**。每行一条 ERE（`grep -E`）与 JS RegExp 兼用正则，`#` 开头为注释。修改必须走公共仓 MR 并同步下方测试用例 |
| `pre-commit-secret-scan.sh` | sh runner（git bash 自带，无额外依赖）。适用于 Java / C++ 等无 node 环境的仓 |
| `secret-scan.js` | node runner。适用于 yorkie / husky 管理 hook 的前端仓 |

> ⚠️ 两个 runner 只是执行器，**不在自身文件里新增正则**——改规则只改 `secret-scan-patterns.conf`，两个 runner 自动生效。

## 部署方式

### 普通仓（脚本入 `.collab/` 版本控制，hook 只做 trampoline）

1. 复制 `pre-commit-secret-scan.sh` 与 `secret-scan-patterns.conf` 到代码仓 `.collab/`。
2. 在代码仓 `.git/hooks/pre-commit` 写入 trampoline（本地文件，不入版本控制）：

```sh
#!/bin/sh
# pre-commit trampoline：调用本仓 .collab/pre-commit-secret-scan.sh（密钥/凭据扫描）
# 源：公共仓 docs/ai-collab-playbook/templates/hooks/README.md（修改请走公共仓 MR）
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
if [ -f "$ROOT/.collab/pre-commit-secret-scan.sh" ]; then
  sh "$ROOT/.collab/pre-commit-secret-scan.sh" "$@"
  exit $?
fi
exit 0
```

3. Linux/macOS 下对两个 `.sh` 文件 `chmod +x`。
4. `.collab/` 内脚本随仓提交后，其余成员 clone 即获得脚本；trampoline 需各成员跑一次（或由 ai-collab-setup 引导完成）。

### yorkie / husky 仓（使用 yorkie/husky 的前端仓）

1. 复制 `secret-scan.js` 与 `secret-scan-patterns.conf` 到代码仓 `.collab/`。
2. 在 `package.json` 的 `gitHooks`（或 husky 配置）中把扫描挂到 pre-commit 最前面：

```json
"gitHooks": {
  "pre-commit": "node .collab/secret-scan.js && lint-staged",
  "commit-msg": "node ./config/commitMsgRule.js"
}
```

3. 提交 `package.json` 与 `.collab/` 变更后，全员 `npm install`（或 `git pull` 后 yorkie 自动刷新 hook）即生效。

## 误报豁免

| 方式 | 用法 | 要求 |
|------|------|------|
| 行内标记 | 该行行尾加注释 `secret-scan:allow` | MR 描述说明豁免理由 |
| 占位符自动豁免 | `changeme` / `placeholder` / `dummy` / `${VAR}` / `ENC()` / `****` / `xxxx` / `<占位>` 命中任一则该行跳过 | 无需操作 |
| 整次跳过 | `ALLOW_SECRET_SCAN=1 git commit ...` | MR 描述说明理由；AI Agent 不得自行使用，须用户决定 |

## 维护：测试用例（改规则时必须同步验证）

用例文件 `test-secrets.txt`（临时 staged 后跑 hook，预期**阻断**）：

```
-----BEGIN RSA PRIVATE KEY-----
password = "Hunter2Secret!99"
password: 'P@ssw0rd123456'
ak: HWAKTEST0123456789AB
sk = "MzJjaGFyYWN0ZXJzU2VjcmV0S2V5MDA"
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.payload.sig
apiKey: "sk-live-9f8e7d6c5b4a3210"
AKIAIOSFODNN7EXAMPLE
```

用例文件 `test-clean.txt`（预期**通过**）：

```
password = ${DB_PASSWORD}
password: ENC(xj9d8f7g6h)
db.password=changeme
api_key = "<your-api-key>"
# 示例占位，行内豁免：token = "fake-token-12345678" secret-scan:allow
int sk = result.getIndex(); // 短变量名，非华为云 SK
System.out.println("thinking"); // 8 字符普通字符串不告警
```

验证方式：在临时 git 仓分别 staged 两组文件执行 `git commit`，确认阻断/通过行为符合预期（正负用例都要过）。

## 与规范的关系

- Playbook 03 §2 红线"密钥不入提示词/文件"的本地防护；
- Playbook 05 §4.1 必检项"无硬编码密钥/凭据"由本钩子自动承载，人审重点转为：豁免标记是否合理、有无 `ALLOW_SECRET_SCAN` 滥用；
- CI 流水线仍是最终门禁，本地扫描只做提前拦截，两者不互相替代。