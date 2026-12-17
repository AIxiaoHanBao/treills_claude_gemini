# 派单提示词模板（复制到 `<task>/dispatch.md` 后填写）

> `scripts/agy-dispatch.sh` 会在最前面自动加上 `Active task: <task-dir>`。

---

你是本项目的**实现方**。按 `.agent/workflows/implement-task.md` 和 `.agents/rules/agy-implementer.md` 执行。

## 目标
<一两句话说明要做成什么，详见任务目录 prd.md / design.md / implement.md>

## 必读
- `<task>/prd.md`、`<task>/design.md`、`<task>/implement.md`
- 规范：`.trellis/spec/<package>/<layer>/index.md` 及其中列出的 <具体文件>
- 其他约束：<项目 CLAUDE.md / AGENTS.md 中适用的规则>

## 允许改动的文件
- `<path/to/file1>`
- `<path/to/dir/>`（仅新增 / 仅修改）

清单外的文件一律不动；确需改动先停下汇报。

## 允许执行的命令
- `<构建命令>`
- `<测试命令>`

禁止：git commit / push、任何写数据库或破坏性脚本。

## 验收标准
1. <可检查的条目：命令 + 期望结果，或可观察行为>
2. <…>

## 汇报格式
按 `.agents/rules/agy-implementer.md` 中"完成后汇报"的固定格式，不写"已通过审查"。

---

### 提交阶段追加（审查通过且用户要求提交时再发）

- 暂存文件：`<file1>` `<file2>`（只暂存这些）
- 提交信息文件：`<path/to/msg.txt>`
- 身份：`git -c user.name="<name>" -c user.email="<email>" commit -F <msgfile>`
- 推送：`git push origin <branch>`
- 汇报：`git log -1 --format='%H %an <%ae> %s'`、`git ls-remote origin <branch>`
