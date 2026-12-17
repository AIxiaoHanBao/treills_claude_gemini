<!-- TRELLIS:START -->
# Trellis Instructions

These instructions are for AI assistants working in this project.

This project is managed by Trellis. The working knowledge you need lives under `.trellis/`:

- `.trellis/workflow.md` — development phases, when to create tasks, skill routing
- `.trellis/spec/` — package- and layer-scoped coding guidelines (read before writing code in a given layer)
- `.trellis/workspace/` — per-developer journals and session traces
- `.trellis/tasks/` — active and archived tasks (PRDs, research, jsonl context)

If a Trellis command is available on your platform (e.g. `/trellis:finish-work`, `/trellis:continue`), prefer it over manual steps. Not every platform exposes every command.

If you're using Codex or another agent-capable tool, additional project-scoped helpers may live in:
- `.agents/skills/` — reusable Trellis skills
- `.codex/agents/` — optional custom subagents

Managed by Trellis. Edits outside this block are preserved; edits inside may be overwritten by a future `trellis update`.

<!-- TRELLIS:END -->

# 协同分工：Claude × Gemini（AGY）

本模板把 Trellis 工作流拆成两个角色，任何 AI 进入本项目都先确认自己是哪一个：

| 角色 | 由谁担任 | 负责 | 不做 |
|---|---|---|---|
| **规划 + 审查（Lead）** | Claude Code | 需求澄清、建 Trellis 任务、写 `prd.md` / `design.md` / `implement.md`、整理 jsonl、派单、审查 diff、复跑验证、写 `check.md`、沉淀 spec | 不亲自写业务代码（用户明确要求除外）；不替实现方提交 |
| **实现 + 提交（Implementer）** | Gemini —— Antigravity CLI（`agy`）或 Gemini CLI | 按任务目录实现、自测、按要求汇报；审查通过后按指定身份提交并推送 | 不改允许清单外的文件；不自评"已通过审查"；未获通知不提交、不推送 |

硬规则（双方都遵守）：

1. **先任务、后代码**：代码改动走 Trellis 任务；规划文档经用户审过才 `task.py start`。
2. **任务目录即合同**：实现方只依据 `.trellis/tasks/<task>/` 里的文档、允许改动文件清单和验收标准工作。
3. **不信自述**：审查结论只来自审查方亲自复跑的命令和读过的 diff。
4. **写库 / 破坏性脚本**必须等用户在对话里明确说"可以"才执行。
5. **提交与推送**只在用户要求时进行，提交身份按项目约定。

完整流程、派单模板、审查清单见 [`docs/collaboration/`](docs/collaboration/README.md)。
