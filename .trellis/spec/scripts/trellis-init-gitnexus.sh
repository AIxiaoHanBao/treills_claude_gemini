#!/usr/bin/env bash
# 把 GitNexus skills 从 .trellis/spec/marketplace 安装到各 AI 平台目录，并建立索引。
# 用法：在项目根目录执行
#   bash .trellis/spec/scripts/trellis-init-gitnexus.sh            # 默认装到 claude + antigravity
#   bash .trellis/spec/scripts/trellis-init-gitnexus.sh claude agent gemini cursor
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
MARKET="$ROOT/.trellis/spec/marketplace/skills"
cd "$ROOT"

platforms=("$@")
[ ${#platforms[@]} -eq 0 ] && platforms=(claude agent)

for p in "${platforms[@]}"; do
  case "$p" in
    claude)   dest=".claude/skills" ;;
    agent|antigravity) dest=".agent/skills" ;;
    agents)   dest=".agents/skills" ;;
    gemini)   dest=".gemini/skills" ;;
    cursor)   dest=".cursor/skills" ;;
    opencode) dest=".opencode/skills" ;;
    *) echo "未知平台: $p（可选 claude agent agents gemini cursor opencode）" >&2; exit 1 ;;
  esac
  mkdir -p "$dest"
  for s in "$MARKET"/gitnexus-*; do
    rm -rf "$dest/$(basename "$s")"
    cp -R "$s" "$dest/"
  done
  echo "✓ GitNexus skills -> $dest"
done

if command -v gitnexus >/dev/null 2>&1; then
  echo "▶ gitnexus analyze（首次建索引可能需要几分钟）"
  gitnexus analyze || echo "⚠ gitnexus analyze 失败，可稍后手动执行"
else
  echo "⚠ 未检测到 gitnexus CLI，装好后执行：gitnexus analyze"
fi
