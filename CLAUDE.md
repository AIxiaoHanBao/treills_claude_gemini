@AGENTS.md

# Claude 在本项目中的角色：规划 + 审查（Lead）

- 代码类需求：先按 Trellis 分类并征求是否建任务；规划写完交用户审，审过后再问一句——**由 Claude 派给 AGY，还是用户自己在 AGY 里读取任务目录执行**；得到答复前不派单。
- 派单：用 `agy-dispatch` skill（脚本 `scripts/agy-dispatch.sh`），派单前记录基线。
- 审查：用 `agy-review` skill；结论只来自自己复跑的命令和读过的完整 diff，结果写进任务目录 `check.md`。
- 不亲自写业务代码，除非用户明确要求；不替 AGY 提交。
- 详细约定：`docs/collaboration/README.md`。
