# Quality Gates, Pitfalls, and Verification

## Quality Gates

The coordinator enforces quality gates by dispatching and evaluating summaries, not by running checks itself.

- After each stage, confirm the subagent summary includes the stage's completion criterion evidence (artifact paths/URLs, SHAs, test results, verification output). If evidence is missing or ambiguous, dispatch a lightweight verification subagent.
- If a stage fails or returns incomplete output, re-dispatch once with the same brief plus the failure detail. If it fails again, stop and report in the final summary; do not wait for user input.
- For Stage 7, require verified issue states, clean worktree, remote branch tracking, and PR URL in the subagent summary. A subagent's claim is not accepted without verification evidence.

## Pitfalls

- **Coordinator doing "small" tasks directly**: reading a file, running `git status`, checking a PR URL, or loading a stage skill in the coordinator wastes main-session tokens and breaks isolation. Delegate every concrete action.
- **Coordinator loading stage skills**: skill bodies consume coordinator context. Put "load skill X" in the subagent brief instead.
- **Chaining stages in one subagent**: each stage is its own `delegate_task` so results return as separate messages and contexts stay isolated.
- **Unexpanded template markers in task goals**: subagents cannot resolve placeholders like `<feature-slug>`. Substitute all variables before dispatching.
- **Publishing tickets before the spec exists**: ticket acceptance criteria trace back to spec user stories.
- **Committing directly to main**: feature branch for all implementation work.
- **Skipping CHANGELOG.md updates**: user-facing changes require an `[Unreleased]` entry only when CHANGELOG.md already exists; do not invent a changelog convention or create the file for the pipeline.
- **Fabricating tracker IDs**: use local files and report paths when no tracker is available.
- **Unverified tracker artifact IDs**: require subagents to self-verify IDs/paths (`gh issue view`, file exists) and include verification evidence in their summary.
- **Ignoring blocking edges**: implement tickets in dependency order; blocked tickets wait.
- **Polling subagent transcripts**: results arrive as messages; polling wastes tool calls and context. A "continue toward your standing goal" nudge while a child runs is not permission to `tail` its live log with `terminal` — report one-line status and end the turn; the completion notification re-enters as a new message.
- **Treating Stage 1 incomplete flag as failure**: artifact existence is the criterion; adopt recommended defaults and advance.
- **Verify patched literals before compiling**: after a non-exact patch, re-read the edited region and diff escaped literals against pre-edit text. For backslash-heavy C++ string literals (JSON contexts with `"` sequences), do not use `patch` at all — rewrite via Python exact-string replacement or `write_file` whole-file; the fuzzy matcher shifts block boundaries and corrupts escaped characters before the build.
- **`write_file` refuses after a rebase/checkout changed mtimes**: `write_file` guards against overwriting a file modified since the last read; a `git rebase`/`checkout`/`merge` that rewrote the file trips this even when content is current. Re-read the file first, or edit with `patch` (fuzzy match, no mtime guard) — do not retry `write_file` blindly.
- **Ending at retro**: Stage 7 is mandatory; retro is not pipeline end.
- **Claiming issues closed without checking**: `Closes #N` closes on merge. Until then report pending auto-close, not `CLOSED`.
- **Closing issues on label/self-report alone**: verify delivery against source files, ADRs, and git log.
- **Skipping `pr` template**: PR body must use Summary / Evidence / Merge Danger.
- **Staging worktree directories**: confirm `.worktree/` ignored before `git add -A`.
- **Scratch-file gitignore**: confirm `.scratch/` (and any spec/ticket scratch dirs) is ignored before `git add -A`; scratch files swept in pollute commits and are hard to untrack cleanly.
- **Ticket-ID drift before dispatch**: to-tickets output changes between dispatches; always `gh issue view <id>` to confirm the number matches its title in the same dispatch as the implement brief; never reuse a ticket number from an earlier session's summary.
- **GUI verification must be real when it matters**: for visual acceptance of a graphical artifact, run it against the host display and capture with the platform-native screenshot tool; headless/offscreen modes are only for logic/state checks. Confirm the captured window is actually visible rather than trusting a black frame. Keep build/CI steps in the project's declared build environment and do not install tooling on the host. Any GUI process started must be shut down with SIGTERM and its exit verified.
- **Unverified push or PR**: require `gh`/`git` verification evidence in summary.
- **Two pipelines, one worktree**: every pipeline gets its own worktree.
- **Same branch in two worktrees**: give each pipeline a distinct branch.
- **Orphaned worktrees**: remove and prune after merge; never abandon.
- **Worktree branch deletion ordering**: remove worktree first; `git branch -d` checks merge against current HEAD, not `main`; verify tip in `main` before `-D`.
- **Divergent worktree merge**: resolve with `--ours` then graft changed hunks; stage only resolved files.
- **CHANGELOG heading duplication after divergent merge**: collapse duplicate `###` groups in `[Unreleased]`.
- **`delegate_task` context strings**: single line, no literal newlines/control characters; escape or compress.
- **Mixing `delegate_task` steer fields with a spawn dispatch**: passing `subagent_id`/`message` with default `action='spawn'` fails with "No tasks provided" and no stage starts. Spawn new stages with `tasks=[{goal, context}]` alone; steer an existing subagent only via `action='steer'` + `subagent_id` + `message`.
- **Missing `goal` in a `tasks[]` entry**: each task object must contain both `goal` and `context`; a `context`-only entry fails with "Task 0 is missing a 'goal'" and the stage never dispatches. Put the stage's completion criterion in `goal` and the background facts in `context`.
- **Relaying Stage 1 questions back with `clarify`**: a grill subagent that returns questions but writes no ADR/glossary artifacts is not a request for user input. Adopt its recommended defaults, record them as assumptions, and re-dispatch Stage 1 with those decisions baked into the brief. Asking the user stalls a pipeline that must run autonomously.
- **Duplicate tickets on an already-populated tracker**: before Stage 3 publishes, sweep the tracker for existing tickets that already cover the spec items. Wire or repair `blockedBy` edges on those tickets instead of creating duplicates; verify each number still matches its title in the same dispatch.
- **Skip diagnosis and write tickets anyway**: for an "app closes by itself" bug, Stage 1 must capture the exact command, exit status, and stderr/log tail; classify crash vs clean exit vs external quit; check default duration/timeout flags before dispatching Stage 3. A clean run-summary matching the default duration means intended behavior, not a crash.

## Verification Checklist

- [ ] Coordinator performed no direct filesystem, terminal, git, gh, or skill-body-loading work; all actions dispatched as subagents.
- [ ] All seven stages dispatched as separate subagents.
- [ ] Each stage's completion criterion verified from subagent summary evidence before next dispatch; ambiguous evidence triggered a verification subagent.
- [ ] Spec published (tracker or scratch) and verified URL/path reported.
- [ ] Tickets published with blocking edges resolved; verified IDs/paths reported.
- [ ] Each reported artifact ID/path verified before next stage.
- [ ] Implementation committed on feature branch (not main).
- [ ] Two-axis review report delivered.
- [ ] Retrospective presented with candidates ordered by severity.
- [ ] CHANGELOG.md updated for user-facing changes.
- [ ] Bug loop executed when blocking bugs found; re-review clean before retro.
- [ ] Stage 7 dispatched after retro; issues closed/pending-auto-close with evidence; branch pushed; PR verified with `pr` template body (or direct-merge variant verified).
- [ ] Each pipeline in its own worktree under `.worktree/`; `.worktree/` ignored; worktrees removed/pruned after merge; `git worktree list` clean.
