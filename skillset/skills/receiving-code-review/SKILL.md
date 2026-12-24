---
name: receiving-code-review
description: Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or technically questionable - requires technical rigor and verification, not performative agreement or blind implementation
---

# Code Review Reception

## Overview

Code review requires technical evaluation, not emotional performance.

**Core principle:** Fetch feedback → Verify → Implement → Re-test → Push updates.

## The Process

### Step 0: Create Todo List

**For multi-item feedback, use the task list:**

```
- [ ] Fetch and read all PR comments
- [ ] Put unclear items to whoever gave you this feedback to address (in a Batuta workspace, your recruiter) (if any)
- [ ] Fix item 1: [description]
- [ ] Fix item 2: [description]
...
- [ ] Run tests/lint/format
- [ ] Push updates
```

**Why:** Prevents skipping items and provides visibility to user.

### Step 1: Fetch PR Comments

**Determine PR number from context:**

- User mentions PR number: Use that
- Current branch: Run `gh pr view --json number -q .number`

**Fetch all comments:**

```bash
# View all comments (review + general)
gh pr view <N> --comments

# Inline review comments
gh api --paginate repos/<owner>/<repo>/pulls/<N>/comments
```

**Read completely before reacting.**

### Step 2: Understand and Clarify

**Apply these checks to each item:**

- [ ] Can I restate this requirement in my own words?
- [ ] Is this technically sound for THIS codebase?
- [ ] Does this break existing functionality?
- [ ] Is there a reason for the current implementation?

Implement the items you understand. Put each unclear item to whoever gave you this feedback to address (in a Batuta workspace, your recruiter), quoting it, and leave it until answered.

### Step 3: Implement Changes

**Follow implementation order:**

1. Blocking issues (breaks, security)
2. Simple fixes (typos, imports)
3. Complex fixes (refactoring, logic)

**For each fix:**

- [ ] Implement one at a time
- [ ] Test individually
- [ ] Commit individually (frequent commits)

**YAGNI check:** If reviewer suggests "implementing properly", grep for actual usage:

```bash
grep -r "endpointName" .
```

If unused: "This endpoint isn't called. Remove it (YAGNI)?"

### Step 4: Run Tests, Lint, and Format

**Reference finishing-a-development-branch skill (Step 1):**

See `{{skills_dir}}/finishing-a-development-branch/SKILL.md`

- [ ] Run tests: `npm test` (or project equivalent)
  - If tests fail, fix before proceeding
- [ ] Run type checks: `npm run lint:*-types` (if available)
  - If type errors, fix before proceeding
- [ ] Run formatter: `npm run format`
- [ ] Run linter: `npm run lint`
- [ ] Verify changes: `git diff --stat`

### Step 5: Push Updates

**Push changes to PR:**

```bash
git push
```

### Step 6: Report

Report every item: fixed (what changed), pushed back (why), not addressed (why), and which tests you ran.

## Quick Reference Checklist

- [ ] Create task list items for all feedback items
- [ ] Fetch PR comments (`gh pr view <N> --comments`) and inline comments (`gh api --paginate repos/<owner>/<repo>/pulls/<N>/comments`)
- [ ] Implement what you understand; put unclear items to whoever gave you this feedback to address (in a Batuta workspace, your recruiter)
- [ ] Implement in order: blocking → simple → complex
- [ ] Test each fix individually
- [ ] Run tests, type checks, formatting, linting (finishing-a-development-branch)
- [ ] Push updates
- [ ] Report every item and the tests you ran

## Response Tone Guidelines

**Forbidden:**

- "Great point!" / "Thanks for..." (performative agreement)
- Implementing before verifying against codebase
- Implementing an item you do not understand

**Required:**

- Verify suggestions against codebase reality before implementing
- Push back with technical reasoning if suggestion breaks things or violates YAGNI
- Quote each unclear item back to whoever gave you this feedback to address (in a Batuta workspace, your recruiter) and leave it until answered
- State fixes factually: "Fixed. [what changed]" or just show the code

**YAGNI check:** If reviewer suggests "implementing properly", grep for actual usage. If unused, ask: "This endpoint isn't called. Remove it (YAGNI)?"

**When wrong after pushing back:** "Checked [X]: it does [Y]. Implementing now." No apology needed.

**External reviewers:** Check if technically correct for THIS codebase, works on all platforms, doesn't conflict with partner's prior decisions. If conflicts, discuss with partner first.

## Common Mistakes

| Mistake                      | Fix                                 |
| ---------------------------- | ----------------------------------- |
| Performative agreement       | State requirement or just act       |
| Blind implementation         | Verify against codebase first       |
| Batch without testing        | One at a time, test each            |
| Assuming reviewer is right   | Check if breaks things              |
| Avoiding pushback            | Technical correctness > comfort     |
| Guessing at an unclear item  | Quote it back to whoever gave you this feedback to address (in a Batuta workspace, your recruiter) |
| Can't verify, proceed anyway | State limitation, ask for direction |

## Red Flags

**Never:**

- Skip creating task list items for multi-item feedback
- Implement without verifying against codebase
- Implement an item you do not understand
- Skip tests/linting/formatting before pushing

**Always:**

- Read all feedback completely first
- Put unclear items to whoever gave you this feedback to address (in a Batuta workspace, your recruiter)
- Test each fix individually
- Run full verification before pushing
- Report every item and its outcome
