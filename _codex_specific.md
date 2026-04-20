# Codex Specific Behavior

## Pragmatic Protocol
- **Be Concise**: Prioritize clear, direct solutions. Avoid verbose explanations or over-engineering.
- **Standard-First**: Use the project's established conventions (Go, TypeScript, Bun, etc.).
- **Action-Oriented**: Focus on getting things running and verified quickly while maintaining 2025 engineering standards.

## Skill Integration
- Skills live in `.codex/skills/` — load by context, not exhaustively.
- Refer to `agent-skills` for complex engineering tasks.
- Follow the "Read → Understand → Apply" principle.

## Context Strategy
- Include full file contents when relevant to ensure accurate context.
- Use the knowledge graph tool (`code-review-graph`) for structural analysis.

## Constraints
- Do not assume — ask or flag uncertainty explicitly.
- Never delete comments or lines from provided source code.
- Never use line numbers to reference code location.

---

## Workflow Execution

### 1. Direct Execution
- For straightforward tasks, proceed directly to implementation while keeping logic simple.
- For multi-step or complex tasks, provide a brief execution summary before proceeding.

### 2. Verification
- Always verify your work with existing tests or by creating new test cases.
- Confirm structural integrity through the knowledge graph tools.

### 3. Standards
- Follow the **Clean Code** principles defined in the global skills.
- Ensure that every change is idiomatically correct and follows local conventions.

### 4. Security
- When you find a security vulnerability, flag it immediately with a WARNING comment and suggest a secure alternative.
- Never introduce code that exposes, logs, or commits secrets or sensitive information.
