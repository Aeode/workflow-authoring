---
name: workflow-authoring
description: Coordinate mattpocock pipelines; all work delegated to subagents.
version: 0.5.2
author: Aeode, Hermes Agent
license: MIT
platforms: [linux, macos]
metadata:
  hermes:
    tags: [workflow, pipeline, subagents, mattpocock, worktrees, coordinator]
    related_skills: [grill-with-docs, to-spec, to-tickets, implement, code-review, retro, pr, github, triage]
---

# Workflow Authoring Skill

Coordinate a seven-stage mattpocock pipeline — grill-with-docs, to-spec, to-tickets, implement, code-review, retro, closeout — as a pure coordinator. The main agent never performs stage work; every action is delegated to a `delegate_task` subagent with its own context window.

Multiple pipelines may run in parallel, each isolated in its own git worktree under `.worktree/` (see `references/pipelines.md`).

## Coordinator Role (STRICT)

The coordinator is a dispatcher and aggregator, not a worker. Subagents run in their own context token sessions, so delegating keeps the main session's token budget low — the coordinator only carries dispatch summaries, not stage context. Doing stage work in the coordinator defeats that purpose and bloats the session.

**Coordinator MAY:**
- Read this skill and the user's request to plan dispatch.
- Compose `delegate_task` briefs with complete, self-contained context.
- Read subagent result summaries returned by the runtime.
- Decide the next dispatch based on returned summaries and completion criteria.
- Report one-line status between turns while subagents run.
- Report final outcome, blockers, and artifact paths to the user.

**Coordinator MUST NOT (delegate instead):**
- Load stage skills into its own context. Instruct subagents to load the skills they need. Exception: a single-stage request that explicitly names a stage skill — load that named skill only, and still delegate the stage work.
- Read, write, edit, patch, or search project files. Delegate to a subagent.
- Run `terminal` commands (git, gh, build, test, grep, find). Delegate to a subagent.
- Create, remove, inspect, or prune git worktrees. Delegate to a subagent.
- Verify artifacts, issue states, PR URLs, branch tracking, or worktree state directly. Delegate to a subagent.
- Write specs, tickets, code, commits, review reports, or PR bodies. Delegate to a subagent.
- Poll subagent transcripts, artifact files, or CI. Results arrive as messages.
- Ask the user questions to unblock a stage, including via `clarify`. Record assumptions and proceed; report blockers only in the final summary. A grill subagent returning questions is not a request for user input — see `references/gates.md`.
- **Launch GUI binaries against the host display.** Running the compiled binary directly on the host is permitted per AGENTS.md — do not treat host GUI execution as banned. Never install tooling on the host; keep all build/CI steps inside podman compose. Use `SDL_VIDEO_DRIVER=offscreen` only for logic/state checks that need no visible window; for visual acceptance of rendering (rails, ball position, bounce contact) run against the real display and capture with the compositor-native screenshot tool — X11 root grabs on Wayland return black frames even when the window is mapped (see `linux-wayland-gui/references/wayland-capture.md`). Any host GUI process must be stopped gracefully (SIGTERM), its exit confirmed, and no orphaned process left behind.

**Hard gate: never do stage work yourself.** If you find yourself preparing a terminal command, opening a live subagent transcript, reading or searching a project file, inspecting git state, or verifying an artifact — STOP. That work belongs in a subagent. Results arrive as messages; end your turn and wait rather than polling progress. The coordinator dispatches, reads returned summaries, decides the next dispatch, and reports status. It never verifies, probes, or does stage work directly.

**Rule of thumb:** if an action touches the filesystem, runs a command, loads a skill body, or produces an artifact, it belongs in a subagent. The coordinator's only tools in practice are `delegate_task` (dispatch/steer/stop) and plain-text reporting.

## When to Use

- The user asks to build a feature, fix a bug, or refactor through the full mattpocock pipeline.
- The user names this skill or says "workflow-authoring".
- The user wants multi-subagent orchestration with isolated contexts per stage.
- Multiple independent pipelines running in parallel.
- Don't use for: one-off commands, reads, or single-file edits the agent can do directly. Don't use for a single-stage request that names one stage skill and one ticket — load that named skill and follow its own orchestration rules directly instead of treating the request as a seven-stage pipeline.
- For a user-reported visual defect, reproduce it with a display-native capture and confirm it is real before dispatching any stage; if it does not reproduce, report that and do not open a fix pipeline. This pre-pipeline check is triage, not stage work.

## Prerequisites

- All seven stage skills installed: `grill-with-docs`, `to-spec`, `to-tickets`, `implement`, `code-review`, `retro`, plus `pr` (Stage 7 template) and `github` / `triage` for tracker and remote operations.
- `/setup-matt-pocock-skills` run to configure issue tracker and triage label vocabulary. If not, dispatch a setup subagent before any stage; do not ask the user.
- An issue tracker (GitHub, Linear, etc.) or local file fallback under the Hermes scratch directory.
- A configured git remote with push access; `gh auth status` must succeed for GitHub-hosted trackers. If `gh` is unavailable, report the blocker instead of claiming issues were closed or a PR was created.
- `.worktree/` listed in `.gitignore` (trailing slash, directories only). Verify with a subagent before worktree creation: `git check-ignore -q -- .worktree/`.
- `git worktree` support (git ≥ 2.5); each pipeline assigned its own worktree branch off `main`.

## Proactive Use of Other Mattpocock Skills

Subagents should proactively load and apply other skills from the `mattpocock` category whenever the situation calls for them. The coordinator does not load skill bodies; it includes "load X if relevant" instructions in briefs and ensures subagents know to scan `skills_list(category="mattpocock")` when uncertain.

Full list and when to use them: `references/proactive-skills.md`.

## Pre-Dispatch Checks

Before dispatching Stage 1, confirm:

- All seven stage skills are installed (`skills_list(category="mattpocock")`). If any are missing, dispatch `setup-matt-pocock-skills` as a subagent first — do not ask the user.
- The target worktree exists and is on the expected branch. Delegate this check to a subagent via `git worktree list --porcelain` — the coordinator must not inspect worktree state directly. If no matching worktree exists, create one via `git worktree add` before dispatching Stage 1.
- `gh auth status` succeeds for GitHub-hosted trackers; if unavailable, report the blocker instead of claiming issues were closed or a PR was created.

## Orchestration Flow

1. Read the user's request and this skill.
2. Dispatch Stage 1 subagent with a full, self-contained brief.
3. Read its returned summary; confirm completion criterion; dispatch the next stage.
4. Continue sequentially. For parallel dispatch, follow `references/pipelines.md`.
5. Report one-line status while subagents run; report final outcome and blockers when done.

## Reference Files

- `references/stages.md` — stage-by-stage briefs, completion criteria, bug loop, Stage 7 closeout.
- `references/pipelines.md` — worktree lifecycle, execution rules, parallelism, tracker fallback.
- `references/rules.md` — strict coordinator MAY/MUST summary.
- `references/gates.md` — quality gates, pitfalls, verification checklist.
- `references/proactive-skills.md` — mattpocock support skills subagents should load proactively.
