---
name: test-scenario-hygiene
description: Use after TDD is finished, to review and clean the testing additions
---

<required>
Add the following steps to your task list:

1. Review git changes to find test scenarios added this session
2. Categorize each test as keep or discard yourself
3. Delete every discard, or ask when one covers critical code
4. Run formatters/linters
5. Report every kept and deleted test, with its reason
</required>

# Overview

After TDD completes, many test scenarios may be temporary scaffolding,
useful during development but adding little long-term value.
You must review and clean up these tests.

### Core Principles

<good-example> Integration test hitting real boundaries </good-example>
<good-example> Unit test for pure utility function </good-example>
<good-example> Durable end-to-end test for user workflow </good-example>
<good-example> Edge case that risks application failure </good-example>

<bad-example> Test that exclusively exercises mocks </bad-example>
<bad-example> Test for stdlib/builtin/library behavior </bad-example>
<bad-example> Brittle test checking internal state </bad-example>
<bad-example> Duplicate coverage for already-tested behavior </bad-example>

## Red Flags

Signs a test should likely be discarded:

- Test name includes "temp", "scaffold", "wip", "todo"
- Test only calls mocked functions and asserts on mock call counts
- Test duplicates coverage from an integration test
- Test asserts on implementation details (private methods, internal state)
- Test was added just to verify a single line of code works
- Test has `skip` or `xfail` markers with no clear reason

## Cleanup Steps

### Step 1: Gather Test Changes

Review all changes from this session to identify added test scenarios.

```bash
# Check staged and unstaged changes
git diff --name-only
git diff --cached --name-only

# If no current changes, check recent commits from this session
git log --oneline -20
git diff HEAD~N..HEAD --name-only  # where N = commits from this session
```

Create a list of all test files that were modified or created.
For each test file, identify the specific test scenarios (functions/methods) that were added.

**If no test changes are found:** Say so in your report and skip to Step 4 (formatters/linters).

### Step 2: Categorize

For each test, decide yourself: is it durable and likely useful over time (tests real behavior, not overly specific to implementation details), or temporary scaffolding (useful during TDD, but brittle, testing a builtin or library, adding little long-term value)? Mark it keep or discard, with a one-line reason, using the principles and red flags above.

### Step 3: Delete

Delete every test you mark discard. Ask only when the test covers critical code as the global CLAUDE.md defines it: a domain rule, money, data, auth, state and lifecycle.

When removing tests, edit the test files to delete the specific test functions/methods. Do not delete entire files unless all tests in the file are being removed.

### Step 4: Run Formatters and Linters

Run the project's formatters and linters yourself and fix what they report. Find them in `AGENTS.md`, `package.json` scripts, `Makefile`, `justfile` or the toolchain's config. If none is configured, note it in your report and proceed.

### Step 5: Report

List every kept and deleted test, with its reason, in your report:

<example>
**Deleted:**
- `path/to/test.ts:87` - scaffolding_test: [reason]
- `path/to/test.ts:102` - mock_only_test: [reason]

**Kept:**
- `path/to/test.ts:42` - test_name: [reason]

**Formatters/linters:** [Ran successfully / No issues / Fixed N issues / Not configured]
</example>
