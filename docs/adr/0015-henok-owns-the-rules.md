# Henok owns the rules, and the code is the truth

2026-10-24

The grill had become a substitute for Henok's own decisions, and spec documents and glossary entries were piling up as context for agents. Now a business rule or a product decision without a documented source comes from Henok: the Definer asks, writes down his answer, and labels no ticket, however small, until he has confirmed its rule in one sentence. Technical questions still carry the Definer's recommendation. The rule lives on the ticket until the merge, and after it the code is the source of truth. Separate specs are gone, ADRs stay, and `CONTEXT.md` gets an entry only when Henok asks for one.

2026-12-24: the Definer now settles technical facts and choices on its own (schema, constraints, model, track, estimate, technical invariants, the split into slices) and records them on the ticket. Henok still confirms every business rule, product decision and scope, and each ticket's risk, since risk decides who merges (ADR 0017). Before labelling, the Definer reads the schema, constraints and production alerts the ticket touches. A step only Henok can run is its own `ready-for-human` ticket and blocks the agent ticket only when its tests or its merge need it.
