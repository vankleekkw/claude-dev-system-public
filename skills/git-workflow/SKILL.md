---
name: git-workflow
description: Git and GitHub workflow — commits, branches, pull requests, conflict resolution. Load when committing work, opening a PR, managing branches, or resolving merge conflicts.
disable-model-invocation: true
allowed-tools: Bash(git *) Bash(gh *)
---

# Git Workflow

## Current Repo State

```!
git status --short
git log --oneline -5
git branch --show-current
```

---

## Commit Standards

**Message format:**
```
<type>: <short summary in present tense, under 70 chars>

<optional body — why, not what. Wrap at 72 chars>
```

**Types:** `feat` | `fix` | `refactor` | `test` | `docs` | `chore` | `perf`

**Rules:**
- Summary line: imperative mood, no period, under 70 chars
- Body: explain *why* the change was made, not what the diff shows
- One logical change per commit — don't bundle unrelated fixes
- Never commit secrets, credentials, or generated files

---

## Branch Naming

```
feat/short-description
fix/issue-or-description
refactor/what-changed
chore/what-it-does
```

---

## PR Workflow

1. Branch from `main` (or the project's base branch)
2. Commit focused, logical units of work
3. Push and open PR: `gh pr create --title "..." --body "..."`
4. PR title follows the same convention as commit messages
5. Link related issues: `Closes #123` in the PR body
6. Self-review the diff before requesting review

**PR body template:**
```
## What
One sentence on what this does.

## Why
Why this change is needed.

## Test plan
How to verify it works.
```

---

## Common Operations

**Undo last commit (keep changes staged):**
```bash
git reset --soft HEAD~1
```

**Amend last commit (not yet pushed):**
```bash
git commit --amend
```

**Pull with rebase (keeps history clean):**
```bash
git pull --rebase origin main
```

**Resolve conflict and continue:**
```bash
# Edit conflicted files, then:
git add <resolved-files>
git rebase --continue   # or git merge --continue
```

**Stash work in progress:**
```bash
git stash push -m "description"
git stash pop
```

---

## Rules
- Never force-push to `main` or shared branches
- Never skip hooks (`--no-verify`) without a documented reason
- Prefer rebase over merge for local branch cleanup
- If a push is rejected, investigate before forcing anything
