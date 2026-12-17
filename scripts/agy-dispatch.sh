#!/usr/bin/env bash
# 由 Claude（Lead）把 Trellis 任务派给 AGY（Gemini 实现方）。
#
# 用法：
#   scripts/agy-dispatch.sh <task-dir> [选项]
#
# 选项：
#   --allow "<命令>"   允许 AGY 执行的 shell 命令（精确匹配，可重复）
#   --repo <path>      额外记录基线的仓库（多仓 / polyrepo package，可重复）
#   --effort <level>   传给 agy 的推理强度（none|low|medium|high|xhigh|max），默认沿用 agy 配置
#   --model <name>     传给 agy 的模型，默认沿用 agy 配置
#   --dry-run          只生成基线、提示词和 settings，不真正调用 agy
#
# 约定：
#   - 派单提示词取自 <task-dir>/dispatch.md（按 docs/collaboration/dispatch-prompt.md 填写），
#     缺失时退回一份最小提示词，但强烈建议先写 dispatch.md。
#   - 基线写到 <task-dir>/baseline.txt，运行日志写到 <task-dir>/agy-run-<时间>.log。
#   - 环境变量 AGY_BIN 可覆盖 agy 可执行文件路径。
set -euo pipefail

die() { echo "✗ $*" >&2; exit 1; }

[ $# -ge 1 ] || { sed -n '2,20p' "$0"; exit 1; }
TASK_DIR="${1%/}"; shift
[ -d "$TASK_DIR" ] || die "任务目录不存在: $TASK_DIR"
[ -f "$TASK_DIR/prd.md" ] || die "$TASK_DIR 缺少 prd.md，先完成规划"

ALLOW=(
  "git status --short"
  "git rev-parse HEAD"
  "git diff"
  "python3 ./.trellis/scripts/task.py current"
)
REPOS=(.)
EFFORT=""; MODEL=""; DRY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --allow)  ALLOW+=("$2"); shift 2 ;;
    --repo)   REPOS+=("$2"); shift 2 ;;
    --effort) EFFORT="$2"; shift 2 ;;
    --model)  MODEL="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    *) die "未知参数: $1" ;;
  esac
done

AGY_BIN="${AGY_BIN:-agy}"
[ $DRY -eq 1 ] || command -v "$AGY_BIN" >/dev/null || die "找不到 agy（可用 AGY_BIN 指定路径）"

TS="$(date +%Y%m%d-%H%M%S)"

# 1) 基线：之后审查时用来区分 AGY 的改动和工作区里原有的未提交改动
{
  echo "# baseline $TS"
  for r in "${REPOS[@]}"; do
    echo "## repo: $r"
    echo "HEAD: $(git -C "$r" rev-parse --verify -q HEAD || echo '-')"
    echo "branch: $(git -C "$r" symbolic-ref --short -q HEAD || echo '(detached)')"
    git -C "$r" status --short 2>/dev/null || true
    echo
  done
} > "$TASK_DIR/baseline.txt"
echo "✓ 基线 -> $TASK_DIR/baseline.txt"

# 2) 提示词
if [ -f "$TASK_DIR/dispatch.md" ]; then
  PROMPT="Active task: $TASK_DIR
$(cat "$TASK_DIR/dispatch.md")"
else
  echo "⚠ 未找到 $TASK_DIR/dispatch.md，使用最小提示词" >&2
  PROMPT="Active task: $TASK_DIR
你是本项目的实现方。按 .agent/workflows/implement-task.md 与 .agents/rules/agy-implementer.md 执行该任务：
读取任务目录上下文，只改允许清单内文件，运行允许的命令，按固定格式汇报。不提交、不推送、不写数据库。"
fi

# 3) 权限白名单
SETTINGS="$(python3 - "${ALLOW[@]}" <<'PY'
import json, sys
print(json.dumps({"permissions": {"allow": [f"command({c})" for c in sys.argv[1:]]}}, ensure_ascii=False))
PY
)"

ARGS=()
[ -n "$EFFORT" ] && ARGS+=(--effort "$EFFORT")
[ -n "$MODEL" ] && ARGS+=(--model "$MODEL")
ARGS+=(--settings "$SETTINGS")

if [ $DRY -eq 1 ]; then
  echo "---- settings ----"; echo "$SETTINGS"
  echo "---- prompt ----";   echo "$PROMPT"
  echo "---- command ----";  printf '%q ' "$AGY_BIN" "${ARGS[@]}" -p "<prompt>"; echo
  exit 0
fi

LOG="$TASK_DIR/agy-run-$TS.log"
echo "▶ 派单给 AGY，日志 -> $LOG"
# 注意：-p 必须放在所有选项之后
"$AGY_BIN" "${ARGS[@]}" -p "$PROMPT" 2>&1 | tee "$LOG"
echo "✓ AGY 已返回。下一步：Claude 按 agy-review skill 审查（不要直接采信上面的自述）。"
