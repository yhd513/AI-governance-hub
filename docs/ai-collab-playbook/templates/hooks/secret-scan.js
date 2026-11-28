#!/usr/bin/env node
/**
 * pre-commit 密钥/凭据扫描（node runner，供 yorkie / husky 的 gitHooks 调用）
 * 规则与 sh 版共用同目录 secret-scan-patterns.conf（唯一规则源，本文件不写正则）。
 * 部署方式：见公共仓 docs/ai-collab-playbook/templates/hooks/README.md。
 * 误报豁免：行内标记 secret-scan:allow；整次跳过 ALLOW_SECRET_SCAN=1（理由须写入 MR 描述）。
 */
'use strict';

const { spawnSync } = require('child_process');
const fs = require('fs');
const path = require('path');

// 仓库根 = 本脚本（约定部署于 <repo>/.collab/）的上一级，与调用时 cwd 解耦
const REPO_ROOT = path.join(__dirname, '..');

if (process.env.ALLOW_SECRET_SCAN === '1') process.exit(0);

function git(args) {
  const r = spawnSync('git', args, { encoding: 'utf8', windowsHide: true, cwd: REPO_ROOT });
  if (r.error || r.status !== 0) return null;
  return r.stdout || '';
}

const patternsFile = path.join(__dirname, 'secret-scan-patterns.conf');
if (!fs.existsSync(patternsFile)) {
  console.error('pre-commit 密钥扫描：规则文件缺失（' + patternsFile + '），跳过扫描');
  process.exit(0);
}
const patterns = fs.readFileSync(patternsFile, 'utf8')
  .split(/\r?\n/).map(l => l.trim())
  .filter(l => l && !l.startsWith('#'))
  .map(p => { try { return new RegExp(p); } catch (e) { return null; } })
  .filter(Boolean);
if (patterns.length === 0) {
  console.error('pre-commit 密钥扫描：规则文件无有效规则，跳过扫描');
  process.exit(0);
}

// 占位符与行内豁免标记（与 sh 版保持一致）
const EXCLUDE = /(secret-scan:allow|changeme|placeholder|dummy|\$\{[^}]*\}|ENC\(|\*{4,}|x{4,}|<[^>]{1,30}>)/;

const files = (git(['diff', '--cached', '--name-only', '--diff-filter=ACMR']) || '')
  .split('\n').map(s => s.trim()).filter(Boolean);
if (files.length === 0) {
  console.log('✅ pre-commit 密钥扫描通过');
  process.exit(0);
}

const hits = [];
for (const f of files) {
  const diff = git(['diff', '--cached', '-U0', '--no-color', '--', f]);
  if (!diff) continue;
  const added = diff.split(/\r?\n/)
    .filter(l => l.startsWith('+') && !l.startsWith('+++'))
    .map(l => l.slice(1));
  for (const line of added) {
    if (EXCLUDE.test(line)) continue;
    if (patterns.some(p => p.test(line))) hits.push(f + '\t' + line.slice(0, 160));
  }
}

if (hits.length > 0) {
  console.error('');
  console.error('❌ pre-commit 密钥扫描：检测到疑似硬编码密钥/凭据，本次提交已阻断。');
  console.error('');
  console.error('命中项（文件\t内容，已截断）：');
  hits.forEach(h => console.error(h));
  console.error('');
  console.error('处理方式：');
  console.error('  1. 真实密钥 → 改为从环境变量 / 配置中心 / 凭据管理服务读取，不要写进代码');
  console.error('  2. 确认误报（测试桩 / 占位符 / 示例）→ 该行行尾加注释标记 secret-scan:allow');
  console.error('  3. 特殊情况确需跳过 → set ALLOW_SECRET_SCAN=1 后重试（在 MR 描述说明理由）');
  console.error('');
  console.error('规则与豁免说明：公共仓 docs/ai-collab-playbook/templates/hooks/README.md');
  process.exit(1);
}

console.log('✅ pre-commit 密钥扫描通过');
process.exit(0);