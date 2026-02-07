#!/bin/bash

SKILLS_DIR="$HOME/.claude/skills"

echo "Installing Claude Skills..."

mkdir -p "$SKILLS_DIR/autopilot"
mkdir -p "$SKILLS_DIR/onboard"
mkdir -p "$SKILLS_DIR/commit"
mkdir -p "$SKILLS_DIR/review-pr"

cp skills/autopilot/SKILL.md "$SKILLS_DIR/autopilot/SKILL.md"
cp skills/onboard/SKILL.md "$SKILLS_DIR/onboard/SKILL.md"
cp skills/commit/SKILL.md "$SKILLS_DIR/commit/SKILL.md"
cp skills/review-pr/SKILL.md "$SKILLS_DIR/review-pr/SKILL.md"

echo ""
echo "Installed:"
echo "  /autopilot  -> $SKILLS_DIR/autopilot/SKILL.md"
echo "  /onboard    -> $SKILLS_DIR/onboard/SKILL.md"
echo "  /commit     -> $SKILLS_DIR/commit/SKILL.md"
echo "  /review-pr  -> $SKILLS_DIR/review-pr/SKILL.md"
echo ""
echo "For autonomous execution, launch Claude Code with: claude -a"
echo "Done."
