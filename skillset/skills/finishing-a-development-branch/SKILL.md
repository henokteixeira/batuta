---
name: finishing-a-development-branch
description: Use this when you have completed some feature implementation and have written passing tests, and you are ready to create a PR.
---

<required>
Add the following steps to your task list:

1. Run the project's test, format, lint and typecheck commands yourself, in the worktree, and fix what fails. Find them in `AGENTS.md`, `package.json` scripts or the toolchain's config (`rustfmt.toml`, `pyproject.toml`, `.golangci.yml`). If the project has none of format, lint or typecheck, say so in your report. Do not open the PR while tests fail.

2. Skip any self review: review comes from fresh eyes, as the global CLAUDE.md says.

3. If on main, master or a protected branch, stop and create a branch with using-git-worktrees first.

4. Push and create a PR. Pushing the feature branch and opening a PR assigned to Henok are approved by the workflow. Requesting review follows the global CLAUDE.md; merging is never approved here.

```bash
# Push branch
git push -u origin <feature-branch>

# Create PR
gh pr create --assignee @me --title "<the outcome, in product words; prefixed by the ticket when there is one>" --body "$(cat <<'EOF'
**<ticket>** · track: <light|full> · risk: <low|medium|high> · [review](<link to the Reviewer's or the bot's review, once posted>)

## Why
<the ticket's rule, as Henok confirmed it> — <what was wrong or missing>

## What changes
- <at most three bullets, in product words, no code identifiers>

## Where to look
<file:line of the critical code and why a mistake there costs; or "nothing critical">

## Test by hand
1. <step> → <what you should see>

## Size
+<added> −<removed> hand-written lines, tests included. Generated: <files, or none>.
EOF
)"
```

The body is read by a human deciding whether to merge: about 200 words, the point first, nothing he does not need. Evidence (test runs, falsification, commit history, send-backs) belongs in the review, never here; alternatives discarded belong in the ticket's decision comment, unless one was contested, then one line under Why. The Size section follows the 300-line ceiling in Code style; generated files are listed so the reader can skip them.

5. Merge main and resolve conflicts if necessary.

```bash
git fetch && git merge main
```

6. Make sure the PR branch CI succeeds. If you see no CI, a merge conflict is the likely cause: go back to step 5.

Wait with `gh pr checks <N> --watch`, then read `gh pr view <N> --json statusCheckRollup`: --watch exits 0 on a network drop. If CI is still running after 30 minutes, report that and stop waiting.

If CI did not pass, examine why and fix the issue, even when you did not cause it. Push a new commit and repeat.

7. If this was a change to a webapp, spin up the server and the ui in a demo localhost link and show me the link so that I can review the changes. In a worktree, copy the gitignored env or config files the server needs to start.

8. Leave the worktree; it is removed when the branch merges.

9. Report every change, every command run and its result, what failed, what you assumed, and what you did not read or test.
</required>
