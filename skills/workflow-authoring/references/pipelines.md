# Parallel Pipelines, Worktrees, and Execution Rules

## Parallel Pipelines via Git Worktrees

**Within one pipeline, stages stay sequential.** Across pipelines, fan-out is allowed: dispatch multiple pipeline instances in parallel, each isolated in its own git worktree under `.worktree/`. Worktrees share the object database but have independent working trees and indexes, so concurrent pipelines never clobber each other's files.

**Worktree lifecycle (all delegated):**

1. **Create (subagent).** Dispatch a subagent to run `git worktree add .worktree/<slug> -b <branch> main`. Git refuses two worktrees on the same branch; every pipeline gets a distinct branch. The subagent reports the absolute worktree path.

   **No commits yet:** `main` may be unborn in a greenfield repo. `git worktree add -b` then infers `--orphan` and checks out an empty tree, so seed first: confirm `.gitignore` lists `.worktree/` (`git check-ignore -q -- .worktree/`), create a non-main branch off unborn HEAD (`git switch -c chore/initial-docs`), commit the existing config/docs there, then `git worktree add -b <branch> .worktree/<slug> chore/initial-docs`. Seed on a non-main branch so no commit lands directly on `main`; fast-forward `main` at closeout from a non-main branch (`git branch -f main <branch>`).
2. **Dispatch.** Pass the worktree absolute path in every subagent brief for that pipeline. Every shell command inside that pipeline runs from the worktree so edits, builds, tests, and commits land there, never in the repo root. File tools must also be given absolute worktree paths — a relative path reads the root copy. A repo-root-relative path silently reads `main`'s copy, so worktree-only artifacts appear missing or stale and subagents waste calls on `find` fallbacks.
3. **Run.** Pipeline stages execute inside the worktree. Stage 4 commits land on the pipeline branch; Stage 5 verifies that they work; Stage 8 pushes and opens the PR.
4. **Retire (subagent).** After PR merge is confirmed and local `main` is fast-forwarded, dispatch a subagent to remove/prune the worktree and delete the local branch. The subagent runs: `git fetch` then `git merge --ff-only main` in the root worktree; `git worktree remove .worktree/<slug>` (`--force` only on a clean worktree); `git worktree prune`; `git branch -d <branch>` (verify tip is in `main` before `-D`; remove worktree before branch deletion; `-d` checks merge against current HEAD, not `main`). Subagent confirms `git worktree list` shows only active worktrees. Never abandon a worktree.

**Do not run a pipeline in the repo root while another pipeline mutates `main` through a worktree.** Keep every pipeline inside its own worktree.

## Execution Rules

### Strict coordinator-only delegation (NON-NEGOTIABLE)

Every pipeline action runs in a subagent. The coordinator never touches the filesystem, never runs commands, never loads stage skill bodies, never verifies artifacts directly, and never writes stage outputs. It only plans, dispatches, reads returned summaries, decides next dispatch, and reports status/outcome.

If the coordinator is tempted to "just quickly check" something, it must dispatch a verification subagent instead. Quick checks accumulate context and violate the token-isolation purpose of the pipeline.

### Autonomous operation

The pipeline runs without user intervention. The coordinator makes dispatch decisions from context and sensible defaults; subagents record assumptions and proceed where human input would be needed. Blockers and failures are reported in the final summary, not as questions.

### Sequential dependency chain

Within one pipeline, each stage's output feeds the next; Stage N+1 starts only after Stage N reports completion. Across pipelines, fan-out is allowed via isolated git worktrees.

### Parallelism within stages

- **Stage 5 (verify)**: single subagent after all implementers finish; re-run it after any rework.
- **Stage 6 (code-review)**: two parallel sub-agents (Standards + Spec) inside the review subagent.
- **Stage 4 (implement)**: independent tickets may run as parallel implement subagents in one worktree; serialize git add/commit.
- **Stage 7 (retro)**: single subagent after verification and review are clean.
- **Stage 8 (closeout)**: single subagent after Stage 7 and clean bug loops.

### No user interviews inside subagents

Subagents cannot ask the user questions and the pipeline never waits for user input. Subagents proceed with sensible defaults and document decisions needing human input as Further Notes/assumptions.

### Tracker publication with local fallback

Publish specs and tickets to the configured tracker. If unavailable, fall back to local files in a scratch directory: one spec `.md`, then numbered ticket files `01+` in dependency order. Report exact paths; never invent remote IDs.

### Between turns

While subagents run, the coordinator does not poll transcripts or artifacts. It reports a one-line status and ends the turn. Results re-enter as new messages.

### Subagent context strings

Keep `context` on a single line with no literal newlines/control characters; JSON cannot contain unescaped control characters, so compress context to one line or escape newlines before dispatching.
