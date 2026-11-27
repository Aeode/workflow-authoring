# Proactive Use of Other Mattpocock Skills

Subagents should proactively load and apply other skills from the `mattpocock` category whenever the situation calls for them. The coordinator does not load skill bodies; it includes "load X if relevant" instructions in briefs and ensures subagents know to scan the available skill catalog when uncertain.

This list is not exhaustive. Subagents should load any mattpocock skill whose trigger matches.

- **`grilling` / `domain-modeling`**: invoked by grill-with-docs (Stage 1); also useful standalone when a plan needs sharpening or domain vocabulary needs alignment.
- **`ask-matt`**: when unsure which pipeline skill fits the situation.
- **`codebase-design` / `domain-modeling`**: when a stage surfaces deep module/domain-modeling questions.
- **`diagnosing-bugs`**: when implementation or review hits a hard bug or performance regression.
- **`grill-me` / `grilling`**: when a decision needs adversarial pressure before committing.
- **`handoff`**: when compacting context between stages or sessions.
- **`improve-codebase-architecture`**: when review or retro reveals structural deepening opportunities.
- **`prototype`**: when a design question is best answered by a throwaway prototype before Stage 4.
- **`verify`**: Stage 5 functional proof; on FAIL it loops back to the earliest wrong earlier skill.
- **`pr`**: Stage 8 closeout — PR body from its Summary / Evidence / Merge Danger template.
- **`research`**: when a stage needs primary-source investigation.
- **`setup-matt-pocock-skills`**: when tracker/triage vocabulary is not configured.
- **`simplify-code`**: when post-implementation cleanup is warranted before review.
- **`spike`**: when a risky assumption needs validation before building.
- **`systematic-debugging`**: when a failure resists straightforward fixes.
- **`tdd`**: during Stage 4 implementation at pre-agreed seams (also called by `implement`).
- **`teach`**: when the user wants to learn a concept encountered during the pipeline.
- **`to-questionnaire`**: when a decision can't be fully answered and needs a structured questionnaire.
- **`triage`**: when moving issues or external PRs through state.
- **`wait-what`**: when a prior message did not land and needs re-pitching.
- **`wayfinder`**: when planning work that spans more than one agent session.
- **`wizard`**: when generating an interactive wizard for a human workflow.
- **`writing-for-agents`**: when writing docs/specs/tickets for agent consumption.
