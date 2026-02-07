---
name: commit
description: Intelligent git commit workflow with staging, conventional commits, and hook handling
---

# Commit Workflow

Smart git commit that handles staging, conventional commit format, pre-commit hooks, and project-specific patterns.

## When to Use

Invoke with `/commit` when you want to create a git commit. This skill automates:
- Selective file staging (never `git add .`)
- Conventional commit message generation
- Pre-commit hook failure handling
- Project-specific commit formats (auto-detected from git log)

## Instructions

### 1. Analyze Current State

Run in parallel:
```bash
git status                    # See staged/unstaged files
git diff                      # Unstaged changes
git diff --staged             # Staged changes
git log --oneline -10         # Recent commit style
```

**Key checks:**
- Don't commit if working tree is clean
- Never stage sensitive files (`.env`, `credentials.json`, `.pem`, `.key`)
- Check if files are already staged (respect user's staging)

### 2. Understand Changes

**Analyze ALL changes that will be in the commit:**
- Previously staged files
- New files to be staged
- Nature of changes (feature/fix/refactor/chore/docs/test)

**Determine commit type:**
- `feat:` - New feature or enhancement
- `fix:` - Bug fix
- `refactor:` - Code restructuring, no behavior change
- `chore:` - Build, deps, config (no user-facing change)
- `docs:` - Documentation only
- `test:` - Test additions/fixes
- `perf:` - Performance improvement
- `style:` - Formatting, whitespace (no logic change)

### 3. Draft Commit Message

**Detect format from git log:**
- If commits have ticket numbers (e.g. `JIRA-123`, `#456`) -> include them
- Otherwise -> standard conventional commit

**Standard format:**
```
feat: add user authentication

- Implement JWT-based auth
- Add login/logout endpoints
- Include session management
```

**With ticket (auto-detected):**
```
feat(PROJ-1234): add user authentication

- Implement JWT-based auth
- Add login/logout endpoints
```

**Message guidelines:**
- **Subject line:** Present tense, imperative mood ("add" not "added" or "adds")
- **Be specific:** "add product card animation" not "update styles"
- **Length:** Subject <= 72 chars, body lines <= 80 chars
- **Why over what:** Explain purpose, not implementation details
- **Accuracy:** "add" = new feature, "update" = enhance existing, "fix" = bug fix

### 4. Stage Files

```bash
# Stage specific files - NEVER use git add .
git add path/to/file1 path/to/file2
```

**Rules:**
- Stage files directly related to the changes
- Never stage `.env*`, `*.pem`, `*.key`, `credentials.*`
- Don't stage unrelated changes (ask user first)
- If user already staged files, respect their selection

### 5. Create Commit

```bash
# Use heredoc for proper formatting
git commit -m "$(cat <<'EOF'
feat: add user authentication

- Implement JWT-based auth
- Add login/logout endpoints
- Include session management
EOF
)"
```

**Then immediately:**
```bash
git status  # Verify commit succeeded
```

### 6. Handle Pre-commit Hook Failures

**CRITICAL: If pre-commit hooks fail:**

**NEVER do this:**
```bash
git commit --amend  # WRONG - modifies previous commit!
```

**ALWAYS do this:**
```bash
# 1. Fix the issue (lint errors, format, etc)
# 2. Stage the fixes
git add path/to/fixed/file
# 3. Create a NEW commit
git commit -m "fix: resolve linting issues"
```

**Why:** When hooks fail, the commit did NOT happen - `--amend` would modify the PREVIOUS commit, potentially destroying work.

**Common hook failures:**
- **ESLint errors:** Fix lint issues, stage, new commit
- **Type errors:** Fix types, stage, new commit
- **Format issues:** Run prettier, stage, new commit
- **Test failures:** Fix tests or skip if intentional (ask user)

### 7. Output

**Success message:**
```
Commit created: feat: add user authentication

Files committed:
- src/services/AuthService.ts
- src/routes/auth.ts
- src/middleware/requireAuth.ts

Status: Working tree clean
```

## Best Practices

**Safety:**
- Never commit secrets or credentials
- Never use `git add .` or `git add -A` - always explicit paths
- Never push without explicit user approval (separate command)
- Never use `--no-verify` unless user explicitly requests it

**Message quality:**
- Mirror existing commit style from `git log`
- Be specific: "add hover animation to product card" not "update component"
- Include "why" in body when non-obvious
- Use present tense, imperative mood

**Hook handling:**
- When hooks fail, always create NEW commit after fixes
- Never amend unless explicitly requested
- Explain what failed and what was fixed

## Notes

- This skill does NOT push to remote - use separate command for that
- Respects project's commit message conventions from git history
- Handles hook failures gracefully - never loses work
- Always creates clean, reviewable commits
