# Claude Code Skills 指南

## 什么是 Skill？

Skill 是 Claude Code 的自定义扩展，本质是一个带 YAML frontmatter 的 `SKILL.md` 文件。

**工作机制：**
1. Claude 启动时读取所有 skill 的 `name + description`（轻量预读，约 100 token）
2. 判断当前任务是否匹配后，自动加载完整 skill 内容
3. 用户也可以用 `/skill-name` 手动触发

---

## 文件结构

### 最小结构
```
.claude/skills/my-skill/
└── SKILL.md
```

### 完整结构（可选）
```
.claude/skills/my-skill/
├── SKILL.md          # 必须
├── REFERENCE.md      # 补充参考资料
└── examples/         # 示例文件
```

### 存储位置
| 范围 | 路径 |
|------|------|
| 项目级 | `.claude/skills/<skill-name>/SKILL.md` |
| 全局级 | `~/.claude/skills/<skill-name>/SKILL.md` |

---

## SKILL.md 模板

```markdown
---
name: skill-name
description: Use when [触发条件，不要总结工作流]
---

# Skill 名称

## 用途
说明这个 skill 解决什么问题，在什么场景下触发。

## 指导原则
1. 第一步：...
2. 第二步：...
3. 第三步：...

## 示例

**输入：** 用户请求 X

**输出：** Claude 应该做 Y，遵循 Z 规则

## 注意事项
- 重要限制或边界条件
- 不应该做的事情
```

### 关键字段说明

| 字段 | 是否必须 | 说明 |
|------|----------|------|
| `name` | 是 | Skill 标识符，用于 `/skill-name` 手动调用 |
| `description` | 是 | Claude 用来判断是否加载，**极其重要** |

### ⚠️ description 的陷阱

```yaml
# 错误 ❌ —— 摘要了工作流，Claude 会跳过正文
description: 执行计划时先做代码审查，再执行任务，最后再审查

# 正确 ✓ —— 只描述触发条件
description: Use when executing implementation plans with independent tasks
```

原因：Claude 可能直接按 description 行动，跳过 skill 正文内容。

---

## Skill 调用 Skill

Skill 之间没有硬性"调用"机制，本质是上下文引导。三种模式：

### 1. 显式引用
```markdown
## 步骤
1. 先运行 `/test` skill 确保测试通过
2. 运行 `/build` skill 构建产物
```

### 2. 隐式触发
只描述行为，Claude 自动关联相关 skill：
```markdown
## 步骤
1. 确保代码质量检查通过
2. 构建项目
```

### 3. Orchestrator 模式
创建一个专门协调其他 skill 的编排型 skill：
```markdown
---
name: release
description: Use when performing a full release cycle
---

按顺序执行：
1. `/test` - 运行测试
2. `/build` - 构建产物
3. `/deploy` - 部署到生产
```

---

## 用 TDD 方式写 Skill（obra/superpowers 方法论）

### 安装 superpowers（全局）

```bash
git -c http.sslVerify=false clone https://github.com/obra/superpowers.git /tmp/superpowers
cp -r /tmp/superpowers/skills/* ~/.claude/skills/
```

安装后在所有 project 中生效，无需重复安装。

### superpowers 包含的 14 个 skill

| Skill | 用途 |
|-------|------|
| `writing-skills` | 用 TDD 方式写 skill |
| `test-driven-development` | TDD 开发流程 |
| `systematic-debugging` | 系统化调试 |
| `executing-plans` | 执行实现计划 |
| `writing-plans` | 制定开发计划 |
| `brainstorming` | 需求探索与设计 |
| `subagent-driven-development` | 子 agent 并行开发 |
| `dispatching-parallel-agents` | 调度并行 agent |
| `using-git-worktrees` | Git worktree 工作流 |
| `finishing-a-development-branch` | 完成开发分支 |
| `requesting-code-review` | 请求代码审查 |
| `receiving-code-review` | 处理审查反馈 |
| `verification-before-completion` | 完成前验证 |
| `using-superpowers` | 框架整体使用指南 |

### writing-skills 的核心：TDD 写 Skill

```
RED    → 先写测试场景（观察没有 skill 时 agent 如何出错）
GREEN  → 写 skill（让 agent 行为符合预期）
REFACTOR → 消除歧义和漏洞
```

**核心原则：** 如果你没有先观察 agent 在没有 skill 时失败，你就不知道这个 skill 是否真的有效。

---

## 参考资源

- [obra/superpowers](https://github.com/obra/superpowers)
- [obra/superpowers-skills（社区）](https://github.com/obra/superpowers-skills)
- [writing-skills SKILL.md](https://github.com/obra/superpowers/blob/main/skills/writing-skills/SKILL.md)
- [agentskills.io 规范](https://agentskills.io/specification)
