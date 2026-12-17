---
name: agy-dispatch
description: 把已审过规划的 Trellis 任务派给 AGY（Antigravity CLI，Gemini）实现。Use when a Trellis task is in_progress and implementation should go to AGY, or the user says 派给 AGY / 让 Gemini 实现 / dispatch to agy.
---

# 派单给 AGY

完整约定见 `docs/collaboration/README.md`。

## 前置条件（缺一不派）
1. 任务状态 `in_progress`（用户已审规划并 `task.py start`）。
2. 已问过用户"由我派单还是你自己在 AGY 里执行"，答案是"由我派"。若用户自己执行：只做第 3、5 步（确认任务目录自洽、记录基线），然后等用户说完成再审查。
3. 任务目录有 `prd.md`；复杂任务还有 `design.md`、`implement.md`；`implement.jsonl` / `check.jsonl` 已列好规范文件。

## 步骤
1. 复制 `docs/collaboration/dispatch-prompt.md` 到 `<task>/dispatch.md` 并填写：目标、必读、**允许改动文件清单**、**允许命令**、**可检查的验收标准**、汇报格式。
2. 确认 dispatch.md 不含密钥、口令、内网地址。
3. 先演练：
   ```bash
   scripts/agy-dispatch.sh <task-dir> --allow "<构建命令>" --allow "<测试命令>" --dry-run
   ```
   核对白名单只含必需命令，没有 commit / push / 写库。
4. 多仓项目给每个子仓加 `--repo <path>`；大改动或并行任务先建独立 worktree / 分支。
5. 正式派单（去掉 `--dry-run`）。脚本写入 `baseline.txt` 和 `agy-run-<时间>.log`。
6. AGY 返回后，**不要转述它的结论**，直接进入 `agy-review` skill。
