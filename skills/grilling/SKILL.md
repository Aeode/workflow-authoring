---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer. Make the recommendation complete enough to stand as the decision itself: a user who answers "yes to all" adopts every recommendation verbatim, so put trade-offs, consequences and amended defaults in the recommendation, not only in the question body.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one. An override of a settled detail reopens every branch that assumed it — surface the downstream consequence explicitly before treating the tree as exhausted.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

## Delegation boundary

Grilling requires direct user interaction: its round-based interview asks the user questions and waits for answers before recomputing the frontier. Delegated subagents (via delegate_task) cannot ask the user questions or pause mid-round for an answer, so grilling cannot be farmed out to a child. When running the mattpocock pipeline (to-spec → to-tickets → implement → code-review → retro) entirely through subagents, skip grilling if the requirements are already explicit and unambiguous, and fold its glossary/ADR duties into the spec stage using domain-modeling instead. Do not attempt to 'interview on the user's behalf' inside a delegated task — that produces assumptions, not shared understanding.
