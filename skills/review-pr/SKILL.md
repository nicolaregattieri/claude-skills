---
name: review-pr
description: Structured PR review for security, performance, and code quality
context: fork
---

# PR Review

Systematic, comprehensive code review for pull requests. Focuses on security, performance, and code quality. Auto-detects stack and applies relevant checks.

## When to Use

Invoke with `/review-pr` or `/review-pr <PR-number>` when reviewing code changes. Can review:
- GitHub PRs (via `gh pr view`)
- Local branch diffs (vs main/master)
- Specific file changes

## Instructions

### 1. Gather Context

**If PR number provided:**
```bash
gh pr view <number> --json title,body,commits,files
gh pr diff <number>
```

**If no PR number (review current branch):**
```bash
git log main...HEAD --oneline    # Commits in this branch
git diff main...HEAD             # All changes vs main
```

**Also check:**
```bash
git log main...HEAD --stat       # Changed files with stats
ls package.json                  # Check if deps changed
```

### 2. Analyze Changes by Category

**Read all changed files** to understand:
- Purpose of the PR
- Scope and complexity
- Potential impact areas

**Categorize changes:**
- New features
- Bug fixes
- Refactoring
- Configuration changes
- Dependency updates
- Schema/API changes

### 3. Review Checklist

#### **Security (CRITICAL)**

- [ ] No unescaped user input rendered as HTML (XSS)
- [ ] User input validated and sanitized
- [ ] No SQL/NoSQL injection vulnerabilities
- [ ] Authentication checks on protected routes
- [ ] Authorization checks (user can access resource)
- [ ] No exposed API keys or secrets in code
- [ ] Secure token storage
- [ ] No `eval()` or dynamic code execution with user input
- [ ] CSRF protection where applicable
- [ ] Rate limiting on public endpoints

#### **Performance**

- [ ] No N+1 query problems
- [ ] No memory leaks (cleanup in effects/listeners)
- [ ] Lazy loading for large components/modules
- [ ] No unnecessary re-renders or recomputations
- [ ] Bundle impact acceptable (check added dependencies)
- [ ] Debouncing/throttling for frequent events
- [ ] Proper pagination for list endpoints
- [ ] Caching for expensive operations

#### **Code Quality**

- [ ] Changes follow existing patterns
- [ ] No circular dependencies
- [ ] Appropriate abstraction level (not over/under-engineered)
- [ ] Code is self-documenting (clear names)
- [ ] No commented-out code blocks
- [ ] All async operations have error handling
- [ ] Type safety (no `any` in critical code)
- [ ] Critical paths have tests
- [ ] Edge cases covered

### 4. Dependency Analysis

**If dependencies changed:**
```bash
git diff main package.json
```

**Review questions:**
- Is this dependency necessary?
- Is it actively maintained?
- Are there lighter alternatives?
- Does it have known vulnerabilities?
- License compatible with project?

### 5. Breaking Changes

**Check for:**
- API contract changes (request/response formats)
- Component prop changes (renamed, removed, type changes)
- Database schema migrations
- Environment variable changes
- Build configuration changes

### 6. Output Format

```markdown
# PR Review: [PR Title]

## Summary
[Brief overview of changes and overall assessment]

## Critical Issues
[Security vulnerabilities, data loss risks, breaking changes]

1. **Issue title** (file:line)
   - Description
   - **Fix:** suggestion with code example

## Major Issues
[Performance problems, missing tests, significant code quality issues]

## Minor Issues
[Style, naming, minor improvements]

## Positive Highlights
[Good patterns, clever solutions worth noting]

## Questions / Clarifications
[Things that need explanation]

## Test Coverage
- What's covered
- What's missing

## Performance Impact
- Bundle size changes
- Runtime concerns

## Security Assessment
- What's safe
- What needs attention

## Recommendation
**[APPROVE / REQUEST CHANGES / COMMENT]**
```

### Severity Guidelines

**Critical (Block merge):**
- Security vulnerabilities
- Data loss or corruption risks
- Breaking changes without migration
- Exposed secrets

**Major (Strongly suggest fixing):**
- Performance issues
- Missing error handling
- Type safety violations
- Missing tests for important features

**Minor (Nice to have):**
- Style inconsistencies
- Naming improvements
- Minor refactoring opportunities

## Best Practices

- Explain *why* something is an issue
- Provide specific fix suggestions with code
- Acknowledge good patterns
- Ask questions instead of making assumptions
- Focus on important issues first
- Don't nitpick style if auto-formatting exists

## Notes

- Uses `context: fork` to auto-select model based on PR size
- Integrates with GitHub CLI (`gh`) when available
- Falls back to local git diff if no PR number provided
- Auto-detects stack and applies relevant checks
- Reviews are non-blocking — final decision is human reviewer
