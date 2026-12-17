# Claude × Gemini（AGY）协同工作流

本文是模板的核心约定：**Claude 负责规划与审查，Gemini（Antigravity CLI `agy` 或 Gemini CLI）负责实现与提交**，两者通过 Trellis 任务目录交接。

## 为什么这样分工

- 规划和审查需要通盘理解需求、规范和影响面，交给 Claude；实现是按图施工，交给 AGY 并行跑。
- 实现方自审不可靠（实践中出现过"自述通过、实际未改全"），所以审查必须换人、并且只认复跑结果。
- 任务目录把需求、设计、执行清单、验收标准、审查记录都落在文件里，换会话、换模型都能接上。

## 总流程

```mermaid
flowchart TD
  U[用户提需求] --> C1[Claude: 分类并征求是否建 Trellis 任务]
  C1 -->|同意| C2[Claude: task.py create<br/>写 prd / design / implement<br/>整理 implement.jsonl / check.jsonl]
  C2 --> R1{用户审规划}
  R1 -->|修改| C2
  R1 -->|通过| C3[Claude: task.py start]
  C3 --> Q{谁来派单?}
  Q -->|Claude 派| D1[Claude: 写 dispatch.md<br/>scripts/agy-dispatch.sh 记录基线并调用 agy]
  Q -->|用户自己启动 AGY| D2[Claude: 确认任务目录自洽并记录基线<br/>用户在 AGY 里执行 /implement-task]
  D1 --> A1[AGY: 读任务目录 -> 实现 -> 自测 -> 固定格式汇报]
  D2 --> A1
  A1 --> V[Claude: agy-review<br/>对比基线、读完整 diff、复跑构建测试、逐条验收]
  V -->|有问题| RW[Claude: 精确问题清单发回 AGY] --> A1
  V -->|3 轮仍不过 / 反复越界| ESC[停下，把选项交给用户]
  V -->|通过| CK[Claude: 写 check.md<br/>沉淀 spec]
  CK --> R2{用户要求提交?}
  R2 -->|是| A2[AGY: /commit-push<br/>只暂存点名文件，指定身份提交并推送]
  A2 --> V2[Claude: git log -1 / git ls-remote 核实]
  V2 --> F[Claude: task.py archive + add_session.py 记日志]
```

## 与 Trellis 阶段的对应

| Trellis 阶段 | 负责方 | 产物 |
|---|---|---|
| 1.0 建任务 | Claude（需用户同意） | `.trellis/tasks/<MM-DD-slug>/task.json` |
| 1.1–1.3 规划 / 调研 / 配上下文 | Claude | `prd.md`、`design.md`、`implement.md`、`implement.jsonl`、`check.jsonl`、`research/` |
| 1.4 激活 | Claude（用户审过规划后） | `task.py start` |
| 2.1 实现 | **AGY** | 代码改动 + 汇报 |
| 2.2 / 3.1 质量检查 | **Claude** | `check.md` |
| 3.3 规范沉淀 | Claude | `.trellis/spec/**` |
| 3.4 提交 | **AGY**（用户要求时） | commit + push |
| 3.5 收尾 | Claude | 归档任务、日志 |

## 派单前（Claude）

派单是一份合同，缺项就不要派：

1. **验收标准**写成可检查的条目（命令 + 期望结果，或可观察的行为）。
2. **允许改动文件清单**（精确到文件或目录）。
3. 相关规范指针：`.trellis/spec/<package>/<layer>/*.md`、项目 `CLAUDE.md` / `AGENTS.md` 中适用的规则。
4. **允许 AGY 执行的命令**（构建、测试、lint），其余一律不放行；禁止提交、推送、写数据库。
5. 要求 AGY 汇报的内容：改了哪些文件及原因、运行了哪些命令及结果。
6. **记录基线**（`git status` + 各仓 HEAD）——工作区里常有别的会话留下的未提交改动，没有基线就分不清谁改的。`scripts/agy-dispatch.sh` 会自动写 `baseline.txt`。
7. 大改动或并行任务，用独立 worktree / 分支。

模板见 [`dispatch-prompt.md`](dispatch-prompt.md)；写好放到 `<task>/dispatch.md`。

## 派单方式

**A. Claude 派单**

```bash
scripts/agy-dispatch.sh .trellis/tasks/12-17-foo \
  --allow "npm run build" --allow "npm test" \
  --effort xhigh
```

- `-p` 在所有选项之后（脚本已处理）。
- 账号不支持 `--mode auto` 时，用 `--settings '{"permissions":{"allow":["command(<精确命令>)"]}}'` 放行（脚本由 `--allow` 生成）。
- 先用 `--dry-run` 看一眼生成的提示词和白名单。

**B. 用户自己启动 AGY**

Claude 确认任务目录自洽（prd / design / implement 自包含、写明允许清单和验收标准）并记录基线；用户在 AGY 中执行 `/implement-task`，完成后告诉 Claude 开始审查。

## 审查（Claude）

**不采信 AGY 的自述**，结论只来自亲自复跑。清单见 [`review-checklist.md`](review-checklist.md)，记录模板见 [`check-template.md`](check-template.md)。要点：

- 对比基线，列出实际改动文件，与允许清单比对；越界改动要么有正当理由，要么回退。
- 读**完整** diff：正确性、边界条件、权限 / 租户范围、被改签名的所有调用方、已跟踪的测试。
- 在干净副本中只带上改动文件重新构建和测试，与基线结果对比，区分"原本就失败"和"新引入的失败"。
- 有代码图谱工具（GitNexus 等）时跑一次变更影响检测。
- 前端页面要实际打开验证，做不到就在报告里写明"未浏览器验证"。
- 逐条验收标准给出 pass / fail 和证据。

**返工**：发精确问题清单（文件、行、问题、期望）；每轮修复后重跑**全部**验收，而不只是改动处。3 轮不过或反复越界，停下把选项交给用户。

全部通过后写 `<task>/check.md`，再告诉用户可以提交。

## 提交与推送（AGY）

- 只在用户要求时进行，由 AGY 执行 `/commit-push`。
- Claude 在派单中写明：要暂存的精确文件、提交信息文件、提交身份（`git -c user.name=... -c user.email=... commit -F <msgfile>`）、目标分支、允许的 git 命令。
- 单人提交策略的项目：提交信息和 PR 描述不加 `Co-Authored-By` / "Generated with" 之类署名行。
- 提交后 Claude 用 `git log -1` 与 `git ls-remote` 核实，不只看 AGY 的汇报。

## 红线

- 写库脚本、数据迁移、删除类操作：用户在对话里明确说"可以"之前一律不执行，派单白名单里也不放行。
- 不把密钥、口令、内网地址写进任务文档、提交信息或日志。
- 同意建任务 ≠ 同意开工；规划审过 ≠ 同意提交。

## 文件索引

| 文件 | 用途 |
|---|---|
| `AGENTS.md` | 全体 AI 共读：Trellis 入口 + 分工硬规则 |
| `CLAUDE.md` | Claude 角色说明 |
| `GEMINI.md` | Gemini / AGY 角色说明 |
| `.agents/rules/agy-implementer.md` | AGY 实现方规则（Antigravity 自动加载） |
| `.agent/workflows/implement-task.md` | AGY `/implement-task` 工作流 |
| `.agent/workflows/commit-push.md` | AGY `/commit-push` 工作流 |
| `.claude/skills/agy-dispatch/` | Claude 派单 skill |
| `.claude/skills/agy-review/` | Claude 审查 skill |
| `scripts/agy-dispatch.sh` | 记录基线 + 生成白名单 + 调用 agy |
| `docs/collaboration/dispatch-prompt.md` | 派单提示词模板 |
| `docs/collaboration/review-checklist.md` | 审查清单 |
| `docs/collaboration/check-template.md` | `check.md` 模板 |
