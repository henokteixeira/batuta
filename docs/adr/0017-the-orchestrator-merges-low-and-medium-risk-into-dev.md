# The Orchestrator merges low- and medium-risk PRs into dev

2026-12-24

From 2026-11-30 to 2026-12-15 every green PR in the Shema workspace waited for Henok, and he typed his merge authority into round notes four times to keep the rounds moving. Now the Orchestrator merges a PR when the ticket's risk is low or medium, the base is `dev`, the fresh Reviewer approved the commit at the PR's head, no finding is open and CI is green. High-risk PRs, PRs into main, master or a release branch, and PRs red on a job that also fails on main still wait for Henok. Branch protection is never bypassed. Henok's hand test moves to `dev` or to the release, which he still merges. A repository with no `dev` gains nothing from this rule, since every PR there targets main.

This amends ADR 0004: Henok no longer merges every PR, only the ones above.
