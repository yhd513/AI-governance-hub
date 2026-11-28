#!/bin/sh
# pre-commit-secret-scan.sh — 密钥/凭据预提交扫描（sh runner）
# 作用：扫描本次 staged 新增行中的疑似硬编码密钥/凭据，命中则阻断提交。
# 规范依据：Playbook 03 §2 红线、05 §4.1 必检项"无硬编码密钥/凭据"。
# 规则文件：同目录 secret-scan-patterns.conf（唯一规则源，不要在本文件内新增正则）。
# 部署方式：见公共仓 docs/ai-collab-playbook/templates/hooks/README.md。
#
# 误报豁免（按优先级，豁免理由须写入 MR 描述）：
#   1) 行内标记：该行包含 secret-scan:allow 则跳过该行
#   2) 整次跳过：ALLOW_SECRET_SCAN=1 git commit ...
# 占位符自动豁免：changeme / placeholder / dummy / ${VAR} / ENC() / **** / xxxx / <占位>

[ "$ALLOW_SECRET_SCAN" = "1" ] && exit 0

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)   # 仓库根 = .collab/ 的上一级（约定部署位置），与调用时 cwd 解耦
PATTERNS_FILE="$SCRIPT_DIR/secret-scan-patterns.conf"
if [ ! -f "$PATTERNS_FILE" ]; then
  echo "pre-commit 密钥扫描：规则文件缺失（$PATTERNS_FILE），跳过扫描"
  exit 0
fi

MATCHES=$(mktemp) || exit 0
RULES=$(mktemp) || exit 0
trap 'rm -f "$MATCHES" "$RULES"' EXIT

# 去掉规则文件中的注释行与空行
grep -v '^[[:space:]]*#' "$PATTERNS_FILE" | grep -v '^[[:space:]]*$' > "$RULES"

# 占位符与行内豁免标记（ERE）
EXCLUDE='secret-scan:allow|changeme|placeholder|dummy|\$\{[^}]*\}|ENC\(|\*{4,}|x{4,}|<[^>]{1,30}>'

# 逐文件扫描 staged 新增行，命中写入 $MATCHES（文件 <TAB> 内容）
git -C "$ROOT" diff --cached --name-only --diff-filter=ACMR | while IFS= read -r f; do
  [ -n "$f" ] || continue
  git -C "$ROOT" diff --cached -U0 --no-color -- "$f" \
    | sed -n 's/^+\([^+]\)/\1/p' \
    | grep -v -E "$EXCLUDE" \
    | grep -E -f "$RULES" \
    | while IFS= read -r hit; do
        printf '%s\t%.160s\n' "$f" "$hit" >> "$MATCHES"
      done
done

if [ -s "$MATCHES" ]; then
  echo "" >&2
  echo "❌ pre-commit 密钥扫描：检测到疑似硬编码密钥/凭据，本次提交已阻断。" >&2
  echo "" >&2
  echo "命中项（文件 <TAB> 内容，已截断）：" >&2
  cat "$MATCHES" >&2
  echo "" >&2
  echo "处理方式：" >&2
  echo "  1. 真实密钥 → 改为从环境变量 / 配置中心 / 凭据管理服务读取，不要写进代码" >&2
  echo "  2. 确认误报（测试桩 / 占位符 / 示例）→ 该行行尾加注释标记 secret-scan:allow" >&2
  echo "  3. 特殊情况确需跳过 → ALLOW_SECRET_SCAN=1 git commit ...（在 MR 描述说明理由）" >&2
  echo "" >&2
  echo "规则与豁免说明：公共仓 docs/ai-collab-playbook/templates/hooks/README.md" >&2
  exit 1
fi

echo "✅ pre-commit 密钥扫描通过"
exit 0