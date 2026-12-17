---
description: 按 Trellis 任务目录实现（AGY 实现方）
---

# Implement Task

1. 定位任务：派单提示首行 `Active task: <path>`，否则运行
   ```bash
   python3 ./.trellis/scripts/task.py current
   ```
2. 读上下文（顺序固定）：`<task>/implement.jsonl` 中每个文件 → `prd.md` → `design.md`（若有）→ `implement.md`（若有）。
3. 列出允许改动文件清单与验收标准；缺失则停止并询问。
4. 记录开工前状态，便于审查方对比：
   ```bash
   git status --short && git rev-parse HEAD
   ```
5. 按 `implement.md` 的顺序实现，只改清单内文件，遵守 `.trellis/spec/`。
6. 运行允许的构建 / 测试命令并保留关键输出。
7. 按 `.agents/rules/agy-implementer.md` 的固定格式汇报。**不提交、不推送。**
