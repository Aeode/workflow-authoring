# Strict Rules and Coordination

## Coordinator Role (STRICT) — summary

The coordinator is a dispatcher and aggregator, not a worker.

**Coordinator MAY:**
- Read this skill and the user's request to plan dispatch.
- Compose `delegate_task` briefs with complete, self-contained context.
- Read subagent result summaries returned by the runtime.
- Decide the next dispatch based on returned summaries and completion criteria.
- Report one-line status between turns while subagents run.
- Report final outcome, blockers, and artifact paths to the user.

**Coordinator MUST NOT (delegate instead):**
- Load stage skills into its own context.
- Read, write, edit, patch, or search project files.
- Run `terminal` commands (git, gh, build, test, grep, find).
- Create, remove, inspect, or prune git worktrees.
- Verify artifacts, issue states, PR URLs, branch tracking, or worktree state directly.
- Write specs, tickets, code, commits, review reports, or PR bodies.
- Poll subagent transcripts, artifact files, or CI. Results arrive as messages.
- Ask the user questions to unblock a stage. Record assumptions and proceed.

## Rule of thumb

If an action touches the filesystem, runs a command, loads a skill body, or produces an artifact, it belongs in a subagent. The coordinator's only tools in practice are `delegate_task` (dispatch/steer/stop) and plain-text reporting.
