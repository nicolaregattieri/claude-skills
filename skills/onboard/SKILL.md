---
name: onboard
description: Analyze a project and generate CLAUDE.md with conventions, patterns, and context.
---

# Onboard

Analyzes a codebase and generates a CLAUDE.md with project conventions, patterns, and context. Run once per project to accelerate every future session.

## When to Use

Invoke with `/onboard` when entering a new or unfamiliar project. Generates a CLAUDE.md in the project root.

## Instructions

### 1. Explore

Run in parallel:
- Read `package.json`, `Makefile`, `Cargo.toml`, `pyproject.toml`, or equivalent to detect stack
- Read directory structure (top 2 levels)
- Read `git log --oneline -20` for commit conventions
- Check for existing config: `.eslintrc`, `.prettierrc`, `tsconfig.json`, `.editorconfig`
- Check for CI: `.github/workflows/`, `.gitlab-ci.yml`, `Jenkinsfile`
- Check for existing CLAUDE.md or .claude/ directory

**If CLAUDE.md already exists:** Read it, suggest improvements, ask before overwriting.

### 2. Detect

From the exploration, identify:

**Stack:**
- Language(s) and version(s)
- Framework(s)
- Package manager (npm, yarn, pnpm, pip, cargo, etc.)
- Build tool (webpack, vite, esbuild, etc.)

**Conventions:**
- Commit message format (from git log)
- File naming patterns (kebab-case, camelCase, PascalCase)
- Directory structure pattern (feature-based, layer-based, etc.)
- Import style (absolute, relative, aliases)
- Test location (co-located, `__tests__/`, `tests/`)

**Available scripts:**
- How to run dev server
- How to run tests
- How to lint
- How to build
- How to type check

**Key files:**
- Entry points
- Config files
- Environment files (note but never read contents)

### 3. Generate CLAUDE.md

Write to project root:

```markdown
# CLAUDE.md

## Stack
<language, framework, package manager, build tool>

## Structure
<brief directory overview — what goes where>

## Commands
| Action | Command |
|--------|---------|
| Dev server | `<command>` |
| Test | `<command>` |
| Lint | `<command>` |
| Build | `<command>` |
| Type check | `<command>` |

## Conventions
- Commit format: `<detected format>`
- File naming: `<detected pattern>`
- Import style: `<detected style>`
- Test location: `<detected pattern>`

## Key Files
- Entry: `<path>`
- Config: `<path>`
- Routes/API: `<path>`

## Notes
<anything unusual or important about this project>
```

Keep it concise — under 50 lines. This file is loaded every session, so every line costs tokens.

### 4. Output

Show the generated CLAUDE.md to the user and confirm it was created.

## Rules

- Never read .env files — only note their existence
- Never overwrite existing CLAUDE.md without asking
- Keep output under 50 lines — concise is better than thorough
- Only document what's detectable — don't guess
- If a project already has .claude/rules, mention them but don't duplicate
