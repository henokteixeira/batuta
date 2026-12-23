---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file: on the ticket, or on a throwaway branch in its own worktree. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window. If you are already a subagent, do the research yourself.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source.
3. Save where your caller named. With no location named, post the findings as a comment on the ticket. With no ticket, commit them on a throwaway `research/<name>` branch in a new worktree (`git worktree add`), never in the caller's checkout or on main.
