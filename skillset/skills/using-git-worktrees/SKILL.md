---
name: using-git-worktrees
description: Use this whenever you need to create an isolated workspace. Optionally symlinks gitignored-but-active content (e.g., `data/`, `.env.local`) from the main worktree to prevent loss on cleanup.
---

<required>
Add the following steps to your task list:

1. Find the worktrees directory.

- Check existing directories using the Bash tool: `ls -d .worktrees 2>/dev/null`
- Create `.worktrees/` if missing.

2. Verify `.worktrees/` is ignored before creating a worktree:

```bash
git check-ignore -q .worktrees/
```

- If `.worktrees/` is not ignored, add it to `$(git rev-parse --git-common-dir)/info/exclude`.

3. Create the worktree

- Come up with a good branch name based on the request.
- Create the worktree with the Bash tool: `git worktree add ".worktrees/$BRANCH_NAME" -b "$BRANCH_NAME"
- cd into the newly created path with the Bash tool: `cd $path`

4. Symlink shared gitignored content.

- Read the .gitignore. Find files that need to be symlinked into the worktree, e.g.
  - credentials
  - env files
  - data /  model caches
- Symlink each file from the main worktree.

Symlinks are bidirectional: data a worktree produces and should keep lives in the main worktree, so multi-hour experiment checkpoints survive worktree cleanup.

5. Auto-detect and run project setup.

```bash
# Node.js
if [ -f package.json ]; then npm install; fi

# Rust
if [ -f Cargo.toml ]; then cargo build; fi

# Python
if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f pyproject.toml ]; then poetry install; fi

# Go
if [ -f go.mod ]; then go mod download; fi
```

- If setup is unclear, read AGENTS.md and README; if still unclear, say so in your report and continue.

6. Run tests to ensure the worktree is clean.

```bash
# Examples - use project-appropriate command
npm test
cargo test
pytest
go test ./...
```

**If tests fail:** record which fail and continue; they are not yours unless the ticket touches them.

**If tests pass:** Report ready.

7. Report Location

```
New working directory: <full-path>
Shared symlinks: <list created — e.g., "data/, .env.local" — or "none">
Tests: <N> passing, <M> failing (<names>)
All commands and tools will now refer to: <full-path>
```

8. Understand that you are now in a new working directory. Your Bash tool instructions from here on out should refer to the worktree directory, not your original directory.

</required>

# Maintaining Working Directory in Worktree

Once you create and enter a worktree, stay within it for the entire
session.

Rules:

1. Do not cd .. out of the worktree root - it takes you outside the
   worktree boundary
2. Run commands from the worktree root or with its absolute path -
   npm run lint from within the worktree, not cd .. && npm run lint
3. If you need to run root-level commands, use the full worktree path:
   <bad-example>
   cd .. && npm run lint
   </bad-example>
   <good-example>
   npm run lint # (from worktree root)
   </good-example>

<good-example>
cd /home/$USER/code/project/.worktrees/branch-name && npm run lint
</good-example>

4. Verify your location frequently:

```bash
pwd  # Should show .worktrees/branch-name in path
git branch  # Should show * on your feature branch, not main
```

5. If you accidentally exit the worktree:

- Immediately recognize it (check if you're on main branch)
- Navigate back: cd /full/path/to/.worktrees/your-branch
- Verify: git branch should show your branch, not main

Red Flags:

- Running git status and seeing "On branch main" when you should be on a feature branch
- Running pwd and NOT seeing .worktrees/ in the path
- Any cd .. command while in a worktree

# Accessing Symlinked Content

Access symlinked content through the relative path from within the worktree. Don't resolve the symlink and use the underlying absolute path.

<good-example>
# Relative path from the worktree root — works regardless of how the chain is configured
checkpoint_path = "data/checkpoints/run_42.json"
</good-example>

<bad-example>
real_path = os.path.realpath("data")
checkpoint_path = f"{real_path}/checkpoints/run_42.json"
</bad-example>

<bad-example>
checkpoint_path = "/absolute/path/to/shared/data/root/<project>/checkpoints/run_42.json"
</bad-example>

If a tool requires an absolute path, construct from the worktree root, not from the resolved symlink target:

<good-example>
absolute_data = f"{os.getcwd()}/data"  # worktree root + relative; the OS follows the chain transparently
</good-example>
