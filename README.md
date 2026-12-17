# Trellis × Claude × Gemini 项目模板

一套开箱即用的 AI 协同开发模板：用 [Trellis](https://github.com/mindfold-ai/trellis) 管任务和规范，**Claude Code 负责规划与审查，Gemini（Antigravity CLI `agy` / Gemini CLI）负责实现与提交**，可选接入 GitNexus 代码图谱。

- Trellis 版本：`0.6.0-beta.8`（`.trellis/.version`）
- 已配置平台：Claude Code（`.claude/`）、Antigravity（`.agent/`、`.agents/`）、Gemini CLI（`.gemini/`）

## 协同模型一览

```
用户需求
  │
  ▼
Claude ── 分类 → 建 Trellis 任务 → prd / design / implement → 用户审
  │
  ▼  派单（scripts/agy-dispatch.sh 或用户自己在 AGY 里 /implement-task）
AGY ──── 读任务目录 → 只改允许清单内文件 → 自测 → 固定格式汇报
  │
  ▼
Claude ── 对比基线 → 读完整 diff → 复跑构建/测试 → 逐条验收 → check.md
  │            └─ 不通过：精确问题清单 → AGY 返工（最多 3 轮）
  ▼  用户要求提交
AGY ──── /commit-push：只暂存点名文件，按指定身份提交并推送
  │
  ▼
Claude ── git log / ls-remote 核实 → 沉淀 spec → 归档任务
```

详细约定：[`docs/collaboration/README.md`](docs/collaboration/README.md)

## 目录结构

```
.
├── AGENTS.md                     # 全体 AI 共读：Trellis 入口 + 分工硬规则
├── CLAUDE.md                     # Claude：规划 + 审查
├── GEMINI.md                     # Gemini / AGY：实现 + 提交
├── .trellis/
│   ├── workflow.md               # Trellis 三阶段工作流（Plan / Execute / Finish）
│   ├── config.yaml               # 会话记录、自动提交、monorepo packages 等配置
│   ├── scripts/                  # task.py / get_context.py / add_session.py …
│   ├── spec/
│   │   ├── backend/ frontend/    # 待填写的项目规范骨架
│   │   ├── guides/               # 通用思考指南
│   │   ├── marketplace/          # GitNexus skills 与基础规范
│   │   └── scripts/trellis-init-gitnexus.sh
│   ├── tasks/00-bootstrap-guidelines/  # 首个任务：填写项目规范
│   └── workspace/                # 每位开发者的会话日志
├── .claude/
│   ├── agents/                   # trellis-implement / check / research 子代理
│   ├── commands/trellis/         # /trellis:continue、/trellis:finish-work
│   ├── hooks/                    # SessionStart / UserPromptSubmit / 子代理上下文注入
│   ├── settings.json
│   └── skills/                   # trellis-* + agy-dispatch + agy-review
├── .agent/
│   ├── skills/                   # Antigravity 版 trellis-* skills
│   └── workflows/                # start / continue / finish-work / implement-task / commit-push
├── .agents/
│   ├── rules/agy-implementer.md  # AGY 实现方规则
│   └── skills/
├── .gemini/                      # Gemini CLI：agents / commands / hooks / settings
├── docs/collaboration/           # 协同流程、派单模板、审查清单、check.md 模板
└── scripts/agy-dispatch.sh       # 记录基线 + 生成权限白名单 + 调用 agy
```

## 快速开始

### 依赖

| 工具 | 用途 | 必需 |
|---|---|---|
| Python 3.9+ | Trellis 脚本与 hooks | 是 |
| [Claude Code](https://claude.com/claude-code) | 规划 / 审查 | 是 |
| Antigravity CLI（`agy`）或 Gemini CLI（`gemini`） | 实现 / 提交 | 是（二选一） |
| Trellis CLI（`npm i -g @mindfoldhq/trellis`） | `trellis update` 升级模板 | 否 |
| GitNexus CLI | 代码图谱、影响分析 | 否 |

### 方式一：用本模板新建项目

```bash
git clone https://github.com/AIxiaoHanBao/treills_claude_gemini.git my-project
cd my-project
rm -rf .git && git init
python3 .trellis/scripts/init_developer.py <你的名字>
```

然后把业务代码放进来，在 Claude Code 中启动会话（SessionStart hook 会自动加载 Trellis 上下文），先做 `00-bootstrap-guidelines` 任务把 `.trellis/spec/` 填成团队真实规范。

### 方式二：叠加到已有项目

```bash
cd your-project
trellis init --claude --antigravity --gemini -u <你的名字>   # 已有 .trellis 可跳过
TPL=/path/to/treills_claude_gemini
cp -R $TPL/docs/collaboration docs/
cp -R $TPL/scripts .
cp -R $TPL/.claude/skills/agy-dispatch $TPL/.claude/skills/agy-review .claude/skills/
mkdir -p .agents/rules && cp $TPL/.agents/rules/agy-implementer.md .agents/rules/
cp $TPL/.agent/workflows/implement-task.md $TPL/.agent/workflows/commit-push.md .agent/workflows/
cp $TPL/CLAUDE.md $TPL/GEMINI.md .          # 已有同名文件时请手动合并
# AGENTS.md：把模板中 <!-- TRELLIS:END --> 之后的「协同分工」一节追加到你的 AGENTS.md
```

### 可选：接入 GitNexus

```bash
bash .trellis/spec/scripts/trellis-init-gitnexus.sh            # 装到 .claude 与 .agent
bash .trellis/spec/scripts/trellis-init-gitnexus.sh claude agent gemini
```

## 日常用法

1. **提需求**：在 Claude Code 里描述需求。Claude 会先问是否建 Trellis 任务，再写规划文档交你审。
2. **审规划**：确认 `prd.md` / `design.md` / `implement.md` 后，Claude 执行 `task.py start`，并问你由它派单还是你自己启动 AGY。
3. **实现**：
   - Claude 派单：`scripts/agy-dispatch.sh <task-dir> --allow "<构建命令>" --allow "<测试命令>"`
   - 自己启动：在 AGY 中运行 `/implement-task`
4. **审查**：AGY 返回后，Claude 用 `agy-review` 复跑验证，结果写入 `<task>/check.md`。
5. **提交**：你确认后，Claude 给 AGY 下发提交指令，AGY 执行 `/commit-push`，Claude 核实远端。
6. **收尾**：`/trellis:finish-work`，沉淀规范、归档任务、记录日志。

## 配置建议

- **只在本地保留 Trellis 数据**：把 `.trellis/config.yaml` 中 `session_auto_commit` 设为 `false`，并在项目 `.gitignore` 加入 `.trellis/`、`.agent/`、`.agents/`、`AGENTS.md`、`.claude/agents/`、`.claude/hooks/`、`.claude/skills/trellis-*/` 等。
- **monorepo / 多仓**：在 `.trellis/config.yaml` 的 `packages` 下声明各子包（独立 git 仓加 `git: true`），规范目录随之变为 `.trellis/spec/<package>/<layer>/`；派单时用 `--repo <path>` 为每个子仓记录基线。
- **单人提交策略**：如团队要求一次提交只署一人，提交信息和 PR 描述不加 `Co-Authored-By` 等署名行（已写入 `/commit-push` 工作流）。
- **升级 Trellis**：`trellis update`。`AGENTS.md` 中 `TRELLIS:START/END` 之外的内容会保留。

## 红线

- 写库、数据迁移、删除类脚本：用户明确同意前不执行，也不放进 AGY 白名单。
- 实现方不自评"已通过审查"；审查方不采信自述。
- 同意建任务 ≠ 同意开工；审查通过 ≠ 同意提交。
