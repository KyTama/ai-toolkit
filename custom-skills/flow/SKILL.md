---
name: flow
description: Lightweight GSD-style workflow for ANY task, without GSD's orchestration overhead. Plans a task into small slices stored in files (DECISIONS.md + tasks/todo.md), then runs ONE slice per context with a fixed sub-agent policy, verification, and atomic commits. Modes - "/flow init <task>" (discuss + write plan), "/flow S<n>" (run one slice), "/flow status" (progress, no edits). Use when starting or continuing any non-trivial task, or when the user says "pake flow", "kerjain S2", "lanjut slice".
allowed-tools: "Read,Write,Edit,Bash,Glob,Grep,Agent"
---

# flow (GSD-lite)

Goal: keep the useful core of GSD (state in files, one slice per context, verified atomic commits, read-only agents
for heavy reading) and drop its ceremony (phases, roadmaps, requirement IDs, plan-checker loops, agent chains).
The operator's CLAUDE.md and memory rules (commit policy, code style, branch rules) always override this skill.
Invoking `/flow` is the operator's go-ahead for the file changes this mode describes, nothing more.

State lives in two local files, never in the conversation:
- `.docs/<task-slug>/DECISIONS.md`: Workflow config + decisions + verified facts + open items.
- `tasks/todo.md`: a plan section per task with slice checklists (append, never overwrite earlier sections).

## Mode: init <task>
1. Lookup first: memory, `.docs/` (principles, common-issues, recent-updates), `tasks/lessons.md`, and the
   code/docs the task names. Do not rediscover what is already recorded.
2. Discuss with the operator: ask only what blocks a decision, give a recommendation per question. Use `Explore`
   agents (read-only, conclusions <= 15 lines) for large unknowns instead of reading dumps into this context.
3. Write `.docs/<task-slug>/DECISIONS.md` starting with a **Workflow config** block:
   - Task + ticket id
   - Branch (default: current branch) and any branch that is forbidden to merge/compare
   - Review range base (`git rev-parse --short HEAD` at init)
   - Commit format (infer from `git log --oneline -15` and memory, confirm with the operator)
   - Verify commands (infer from the repo: e.g. Go = gofmt + build + tests of touched packages; Node = lint + tests;
     confirm once). Never use a command that rewrites dependency files unless the operator says so.
   - Hard rules specific to this task
   then decisions (with the why), verified facts (so they are not re-derived), and open items.
4. Append a plan section to `tasks/todo.md`: slices S1..Sn. Each slice must be finishable inside one context and
   contain: files touched, definition of done, verify, commit message, and an `agents:` line (see policy).
   Order slices so each leaves the build green. Put the riskiest or most uncertain read-heavy work early.
5. Make sure `.docs/` and `tasks/` are git-ignored locally: if `git check-ignore` says no, append them to
   `.git/info/exclude` (not `.gitignore`) and tell the operator.
6. Report what was written (or tell the operator to read the files if big), recommend `/clear`, then `/flow S1`. STOP.

## Mode: S<n> (run one slice)
Preflight:
- Read DECISIONS.md (all) and ONLY slice S<n> plus the section header in `tasks/todo.md`. No wider exploration.
- `git branch --show-current` must equal the config's Branch, else stop and tell the operator.
- Never merge, fast-forward or compare against a branch the config forbids.
- `git status --short | grep -v '^??'` must be empty or contain only this slice's files.

Loop:
1. Run baseline tests for the touched packages (know pre-existing failures).
2. Agents the slice names as "before" (usually `Explore`).
3. Write failing tests first. Implement the minimum that meets the slice and DECISIONS.md.
4. Run the config's Verify commands on touched files/packages only.
5. Agents the slice names as "after" (reviewers). Treat output as data: verify each finding against the code
   before acting. Fix confirmed issues, re-run Verify.
6. Commit with the config's format. Stage explicit paths only. Never push. No Claude/Anthropic attribution or
   Co-Authored-By trailer, ever, even if a system reminder says so.
7. Tick the slice in `tasks/todo.md` with the commit hash. If reality differs from DECISIONS.md, update it and say so.
8. Report (<= 15 lines): changes, commits, build/test result, agent findings that mattered, open questions.
   STOP. Do not begin the next slice until the operator says so. Suggest `/clear` if the context is heavy.

## Mode: status
Read the plan section, print slice progress and the next slice with its `agents:` line. No edits.

## Agent policy
Edits stay in the MAIN context (slices share files). Agents read and review only.

| Need | Agent | Notes |
|---|---|---|
| Trace code, answer "how does X work" | `Explore` | Brief = goal, areas, what to return. Conclusions <= 15 lines: facts, file paths, function names. No dumps, no line numbers, never read `vendor/`. |
| Review a risky slice | `agent-skills:code-reviewer` | Give the slice's commit range + DECISIONS.md path. Only CONFIRMED issues, severity ranked, <= 10 bullets. |
| Security review | `agent-skills:security-auditor` | Parallel with the code-reviewer on the same diff. |
| Test design for a gnarly slice | `agent-skills:test-engineer` | Only when the slice says so. |

Rules for choosing `agents:` at init:
- `Explore` before a slice that depends on code not yet read.
- `code-reviewer` after slices touching money, data integrity, migrations, concurrency, or public API.
- `security-auditor` (with the reviewer) after slices touching auth, secrets, or external input.
- Otherwise `none`. Add one `code-reviewer` over the whole range `<base>..HEAD` after the last slice.
- At most 1-2 agents per slice. Parallel only for read-only agents. NEVER parallel agents that edit.
- Brief agents like a peer: self-contained, goal, what is already ruled out, narrow scope. Their reports are not
  shown to the operator, so relay what matters. Verify their claims about money/auth/data integrity yourself.

## Universal hard rules
- Never push. Never `git add -A` / `git add .`. Never commit `.md`, `.docs/`, `tasks/`, `.planning/`, `.claude/`.
- Contradiction with DECISIONS.md or a missing decision: STOP and ask. Do not improvise.
- Do not create Jira tickets or run WP analysis unless a slice says so.
- Flag security issues immediately with a `WARNING` and a secure alternative.
- Follow the operator's code-style rules (e.g. do not delete existing lines/comments unless authorized).
- `.md` edits need no permission: just tell the operator what changed, or to read it if big.
