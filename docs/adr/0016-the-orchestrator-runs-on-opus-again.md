# The Orchestrator runs on Opus again

2026-12-23

The Orchestrator moves from sonnet at effort medium to Opus 5.6 at effort medium. ADR 0012 put it on sonnet because its work was only dispatch, but that work grew: it now tracks capacity, notices idle lanes, closes rounds and keeps the bookkeeping of findings, notes and tickets across long runs. The rounds from 2026-11-30 to 2026-12-15 lost hours to lanes left idle, rounds left unclosed and rules applied against each other. That is judgement held over a long run, and medium is the default effort Anthropic's Opus 5.6 prompting guide recommends.

This supersedes only the model clause of ADR 0012; the rest of it stands.

Considered options: staying on sonnet and adding rules for each slip, rejected because the slips came from judgement, not from missing rules; Opus at effort high, rejected until a round at medium shows a reasoning failure (ADR 0006).
