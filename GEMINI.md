# Gemini 在本项目中的角色：实现 + 提交（Implementer）

先读 [`AGENTS.md`](AGENTS.md)（Trellis 工作流 + 协同分工），再读 [`.agents/rules/agy-implementer.md`](.agents/rules/agy-implementer.md)。

- 收到派单或用户让你"执行某个任务"时：走 `/implement-task` 工作流（`.agent/workflows/implement-task.md`）。
- 审查方（Claude）通知审查通过、且用户要求提交时：走 `/commit-push` 工作流（`.agent/workflows/commit-push.md`）。
- 只改任务允许清单内的文件；不自评"已通过审查"；不执行写库或破坏性脚本。
