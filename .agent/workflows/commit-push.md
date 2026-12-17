---
description: 审查通过后按指定身份提交并推送（AGY 实现方）
---

# Commit & Push

前提：审查方已给出"审查通过"，且用户要求提交。缺一不可。

1. 只暂存派单点名的文件（不要 `git add -A` / `git add .`）：
   ```bash
   git add -- <file1> <file2> ...
   git diff --cached --stat
   ```
   核对暂存清单与点名清单完全一致。
2. 用派单给出的身份和提交信息文件提交，例如：
   ```bash
   git -c user.name="<name>" -c user.email="<email>" commit -F <msgfile>
   ```
   项目若为单人提交策略，提交信息里不加 `Co-Authored-By` 之类的协作者行。
3. 推送到派单指定的分支：
   ```bash
   git push origin <branch>
   ```
4. 汇报：`git log -1 --format='%H %an <%ae> %s'` 和 `git ls-remote origin <branch>` 的输出。
