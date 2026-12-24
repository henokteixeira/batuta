# Every PR gets the Reviewer

2026-12-24

Light-track PRs were reviewed by the GitHub review bot, woken by requesting João's review in shemaobt. In the 2026-11-30 to 2026-12-15 rounds the fresh Reviewer, with its delta re-review, was what caught real regressions. Now every PR, light and full, gets the Reviewer, which also falsifies the tests on critical code. The bot and João's review leave the agents' flow; agents do not request them. The light track still skips the written plan. The Orchestrator merging PRs (ADR 0017) relies on this review.

This amends ADR 0012 and ADR 0013, which gave light-track PRs no Reviewer.
