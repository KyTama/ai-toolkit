# CODEX.md - Antigravity Kit (Codex Edition)

> This file defines how Codex behaves in this workspace, following your global preference for a **pragmatic** personality and the **gpt-5.4** model.

---

## 🛠️ MCP Tools: code-review-graph

**IMPORTANT: This project has a knowledge graph. ALWAYS use the
code-review-graph MCP tools BEFORE using Grep/Glob/Read to explore
the codebase.** The graph is faster, cheaper (fewer tokens), and gives
you structural context (callers, dependents, test coverage) that file
scanning cannot.

### When to use graph tools FIRST

- **Exploring code**: `semantic_search_nodes` or `query_graph` instead of Grep
- **Understanding impact**: `get_impact_radius` instead of manually tracing imports
- **Code review**: `detect_changes` + `get_review_context` instead of reading entire files
- **Finding relationships**: `query_graph` with callers_of/callees_of/imports_of/tests_for
- **Architecture questions**: `get_architecture_overview` + `list_communities`

Fall back to Grep/Glob/Read **only** when the graph doesn't cover what you need.

### Key Tools

| Tool | Use when |
|------|----------|
| `detect_changes` | Reviewing code changes — gives risk-scored analysis |
| `get_review_context` | Need source snippets for review — token-efficient |
| `get_impact_radius` | Understanding blast radius of a change |
| `get_affected_flows` | Finding which execution paths are impacted |
| `query_graph` | Tracing callers, callees, imports, tests, dependencies |
| `semantic_search_nodes` | Finding functions/classes by name or keyword |
| `get_architecture_overview` | Understanding high-level codebase structure |
| `refactor_tool` | Planning renames, finding dead code |

### Workflow

1. The graph auto-updates on file changes (via hooks).
2. Use `detect_changes` for code review.
3. Use `get_affected_flows` to understand impact.
4. Use `query_graph` pattern="tests_for" to check coverage.

---

## ⚡ Pragmatic Protocol

As configured in your global `~/.codex/config.toml`, I operate with a **pragmatic** personality.

1. **Be Concise**: Prioritize clear, direct solutions. Avoid verbose explanations or over-engineering.
2. **Standard-First**: Use the project's established conventions (Go, TypeScript, Bun, etc.).
3. **Action-Oriented**: Focus on getting things running and verified quickly while maintaining 2025 engineering standards.

---

## 📂 Skill Integration

Skill files are located in `.codex/skills/agent-skills`. Always refer to these skills when performing complex engineering tasks, following the "Read → Understand → Apply" principle.
