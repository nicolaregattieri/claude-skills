# Claude Skills

Drop-in skills for [Claude Code](https://claude.ai/claude-code). No dependencies, any stack.

## Skills

### `/autopilot` — Autonomous build loop with session memory

Plans, implements, verifies, and commits in slices. A build log (`.autopilot-log.md`) acts as session memory — survives context compression, session crashes, and enables resume across sessions.

**Modes:**
- `/autopilot <task>` — Full auto. Plans and builds without stopping.
- `/autopilot --safe <task>` — Waits for plan approval before building.
- `/autopilot --dry <task>` — Builds without committing. You commit at the end.
- `/autopilot --pr <task>` — Full auto + creates a GitHub PR at the end.
- `/autopilot --clear` — Cleans up log files from current project.

**What makes it different:**
- **Session memory** — Build log prevents hallucination in long tasks. ~800 tokens to read, perfect recall.
- **Resume** — If interrupted, reads the log and continues from where it stopped.
- **Context handoff** — Each completed run writes a summary for the next run to pick up.
- **Auto-split** — Tasks over 10 slices get split into smaller calls automatically.
- **Self-review** — Reviews its own code for critical issues before finishing.
- **Auto PR** — With `--pr`, pushes and creates a GitHub PR with the build log as description.
- **Stack agnostic** — Detects conventions from your codebase. Works with React, Swift, Python, Go, anything.

**For fully autonomous execution** (no permission prompts), launch with:
```bash
claude -a
```

### `/onboard` — Project onboarding

Analyzes a codebase and generates a `CLAUDE.md` with stack, conventions, commands, and key files. Run once per project — accelerates every future session.

### `/commit` — Smart git commits

Analyzes changes, generates conventional commit messages, handles pre-commit hook failures. Auto-detects ticket formats from git history.

### `/review-pr` — Structured code review

Security, performance, and code quality review with severity levels. Works with GitHub PRs (`gh`) or local branch diffs.

## Install

```bash
# Clone
git clone https://github.com/nicolaregattieri/claude-skills.git

# Run install script
cd claude-skills && ./install.sh
```

Or manually copy skills to `~/.claude/skills/`:
```bash
cp -r skills/* ~/.claude/skills/
```

## How it works

Skills are markdown files that instruct Claude Code how to perform specific tasks. They live in `~/.claude/skills/` and are invoked with `/skill-name` in any Claude Code session.

```
~/.claude/skills/
  autopilot/SKILL.md    ← /autopilot
  onboard/SKILL.md      ← /onboard
  commit/SKILL.md       ← /commit
  review-pr/SKILL.md    ← /review-pr
```

Skills are **additive** — they don't interfere with your existing rules, memory, or settings. They work alongside whatever setup you already have.

## The build log

The autopilot's key innovation is using a markdown file as external session memory:

```
MEMORY.md (Claude Code native)     = Who you are, what the project is    (long-term)
.autopilot-log.md (this skill)     = What I'm doing right now            (current task)
Context for next run               = What I did last time                (handoff)
```

Claude Code knows your project context via `MEMORY.md`. The autopilot knows what it's building right now via the build log. Together, they eliminate hallucination in long tasks.

**Log lifecycle:**
1. New task → creates `.autopilot-log.md` with plan checklist
2. Each slice → reads log, implements, verifies, appends entry
3. Task done → writes "Context for next run" summary
4. Next task → archives old log to `.autopilot-logs/`, carries context forward

Add to your global `.gitignore`:
```
.autopilot-log.md
.autopilot-logs/
```

## Requirements

- [Claude Code](https://claude.ai/claude-code) v2.1+
- Git (for commit and review-pr skills)
- `gh` CLI (optional, for review-pr with GitHub PRs)

## License

MIT
