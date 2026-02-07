---
name: autopilot
description: Autonomous plan → implement → verify loop. Step away and let Claude build.
---

# Autopilot

Autonomous build mode. Plans, implements, verifies, and commits in a loop with session memory. Works with any stack, any project. No dependencies on external rules or config.

## Modes

- `/autopilot <task>` — Full auto (default). No stops. Plans and builds without waiting. Commits each slice.
- `/autopilot --safe <task>` — Safe mode. Plans and waits for approval before building.
- `/autopilot --dry <task>` — Builds everything but does NOT commit. At the end, user decides how to commit.
- `/autopilot --pr <task>` — Full auto + creates a GitHub PR at the end using the build log as description.

Flags can combine: `/autopilot --dry <task>` = full auto, no commits. `/autopilot --safe --pr <task>` = approve plan, then auto-build + PR.

## Setup

For fully autonomous execution (no permission prompts), launch Claude Code with:
```bash
claude -a
```
Or add an alias: `alias autopilot='claude -a'` then use `autopilot "/autopilot <task>"`.

Without `-a`, Claude may pause to ask permission for shell commands.

## Instructions

### Phase 0: Branch

- Check current branch with `git branch --show-current`
- If on `main` or `master`: create and checkout a new branch based on the task (e.g. `feat/add-search-functionality`)
- If already on a feature branch: stay on it
- Branch naming: `feat/`, `fix/`, `refactor/` + kebab-case description

### Phase 1: Plan

1. If memory or project rules exist, read them for context. If not, skip — they are optional.
2. Explore the codebase — understand structure, patterns, dependencies, tech stack
3. Detect project conventions: commit style (from `git log`), file structure, naming patterns, available scripts (`package.json`, `Makefile`, etc.)
4. Create a task list (TaskCreate) with concrete slices (1 slice = 1 committable unit)
5. **Log handling:**
   - Check if `.autopilot-log.md` exists
   - **If exists with unchecked slices (`[ ]`):** This is a resume — read the log, skip completed slices, continue from next pending
   - **If exists and all done (`[x]`):** Copy the `## Context for next run` section, archive the log to `.autopilot-logs/<branch-name>-<date>.md`, then create fresh log with that context as `## Previous`
   - **If not exists:** Create new `.autopilot-log.md`
6. Write the full plan to the log header — all slices with status `[ ]` so resuming sessions know what's pending:

```markdown
# Autopilot Log - <branch or task name>

**Task:** <original task description>
**Started:** <date>
**Stack:** <detected stack, e.g. React + TypeScript, Swift, Python + Django>

## Previous (only if archived log existed)
<2-3 lines summarizing what was built in the last autopilot run. Focus on what exists now, not how it was built.>

## Plan
- [ ] Slice 1: <title>
- [ ] Slice 2: <title>
- [ ] Slice 3: <title>
...

---
```

7. **Safe mode:** Present plan and wait for user approval
8. **Default mode:** Skip approval, start building immediately

### Phase 2: Build Loop

For each slice, update task status to in_progress, then:

**Default mode:**
```
READ LOG → IMPLEMENT → VERIFY → FIX (if needed) → STAGE → COMMIT → WRITE LOG → next slice
```

**Dry mode:**
```
READ LOG → IMPLEMENT → VERIFY → FIX (if needed) → STAGE → WRITE LOG → next slice
```

**Read Log (before each slice):**
- Read `.autopilot-log.md` to recall all previous slices
- This is your session memory — trust it over compressed context

**Implement:**
- Write the code for this slice only
- Follow existing project patterns detected in Phase 1
- Prefer editing existing files over creating new ones
- Do not ask the user questions — make reasonable decisions and document them in the log

**Verify:**
- Auto-detect available checks from the project: `package.json` scripts, `Makefile`, linters, type checkers, test runners
- Run what exists. Common examples: `npm test`, `yarn lint`, `tsc --noEmit`, `pytest`, `swift build`, `cargo check`
- If no checks exist, review code for obvious issues (imports, types, logic errors)
- Never skip this step

**Fix:**
- If verify fails, fix and re-verify
- Max 3 fix attempts per slice — if still failing, stop and explain why

**Stage (always):**
- `git add` specific files from this slice (never git add .)
- Always stage after verify passes, regardless of mode

**Commit (skip if --dry):**
- Conventional commit message matching project style (detected from `git log`)
- Never git push

**Write Log (after each slice):**
- Append to `.autopilot-log.md` in this format:

```markdown
## Slice N: <short title>
- **What:** What was built/changed in plain language
- **Files:** List of files created/modified
- **Changes:** Key functions/components created or modified (e.g. `UserService.authenticate()`, `LoginForm`)
- **Decisions:** Any choices made and why
- **Commit:** The commit hash and message (or "staged — not committed")
- **State:** What the project can do now that it couldn't before
```

Keep each entry concise (5-8 lines max). Write as if explaining to a colleague what you just did.

**Track:**
- Mark slice as completed (TaskUpdate)
- Update the plan checklist in the log header: `- [ ]` → `- [x]`
- Move to next slice

### Phase 3: Self-Review

After all slices are done, before summary:

1. Read all changed files: `git diff main...HEAD`
2. Review for critical issues only: security vulnerabilities, broken imports, obvious bugs
3. If critical issues found: fix them, stage, commit as `fix: resolve <issue>`, log the fix
4. Do NOT nitpick style or suggest improvements — only fix what would break or is unsafe

### Phase 4: Summary

After self-review:

1. Read `.autopilot-log.md` for the full picture
2. Output final summary to the user
3. **If --dry:** List all changed files and suggest a single commit message based on all slices
4. **If --pr:** Push branch and create PR (see Phase 5)
5. Add to the log:

```markdown
## Done
- Slices completed: X/Y
- Total files changed: (list)
- Issues encountered: (if any)
- Next steps: (if any manual action needed)

## Context for next run
<2-3 lines summarizing what the project can do now. Written for a future autopilot session that knows nothing about this run.>
```

### Phase 5: Create PR (only if --pr)

1. Push branch: `git push -u origin <branch-name>`
2. Generate PR body from the build log:
   - Title: concise description from the task (under 70 chars)
   - Body: use the log's plan checklist + slice summaries
3. Create PR:
```bash
gh pr create --title "<title>" --body "$(cat <<'EOF'
## Summary
<2-3 bullet points from the log>

## Changes
<plan checklist with all items checked>

## Slices
<slice entries from the log — What + Files + State only>

Generated with [autopilot](https://github.com/nicolaregattieri/claude-skills)
EOF
)"
```

## Rules

- Never git push unless `--pr` flag is set (and only in Phase 5)
- Never skip verification
- Never ask the user questions during execution — decide and document
- Stop only if truly ambiguous (e.g. conflicting requirements) — explain why
- One commit per slice (unless --dry)
- Always read the log before starting a new slice
- Always write to the log after completing a slice
- Follow project conventions detected from the codebase, not hardcoded patterns
- Max context guard: if task has 10+ slices, stop and split into separate `/autopilot` calls of 5-8 slices each. Output the suggested calls for the user.
- Clean up: remind user they can delete `.autopilot-log.md` when done (or keep for reference)

## Maintenance

- `/autopilot --clear` — Deletes `.autopilot-log.md` and `.autopilot-logs/` from the current project. Asks for confirmation first.
