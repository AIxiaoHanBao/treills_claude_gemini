---
name: agy-review
description: 审查 AGY（Gemini 实现方）交回的改动，复跑验证并写 check.md。Use after AGY reports a Trellis task done, or the user says 审查 AGY 的改动 / review agy's work.
---

# 审查 AGY 的改动

原则：**不信自述**，结论只来自自己复跑的命令和读过的完整 diff。清单：`docs/collaboration/review-checklist.md`；记录模板：`docs/collaboration/check-template.md`。

## 步骤
1. 读 `<task>/baseline.txt`、`dispatch.md`、最新 `agy-run-*.log`。
2. 对每个仓：`git status --short`、`git diff <基线HEAD>` 与基线比较，得出 AGY 实际改动清单，对照允许清单。
3. 读完整 diff，按清单第 2 节逐项检查；被改签名的调用方用代码搜索 / 代码图谱确认。
4. 在干净副本（基线 HEAD + 仅本次改动文件）里构建、测试、类型检查；失败项与基线对比。
5. 页面类改动用浏览器实际操作验证，做不到就写明。
6. 逐条验收标准给 pass / fail + 证据。
7. 有问题：给 AGY 发精确问题清单（文件 : 行 — 问题 — 期望），返工后从第 2 步全量重来。第 3 轮仍不过或反复越界，停下向用户给选项。
8. 全部通过：写 `<task>/check.md`，值得沉淀的写回 `.trellis/spec/`（`trellis-update-spec`），告诉用户可以提交并列出建议暂存文件。
9. 用户要求提交后：给 AGY 发 dispatch-prompt.md 中"提交阶段追加"内容；完成后用 `git log -1`、`git ls-remote` 核实。
