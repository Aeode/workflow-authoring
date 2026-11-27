# Pipeline Stages

Run stages in this exact order. Each stage is a separate subagent delegation — never chain stages inside a single subagent. Stage 8 starts only after Stage 7 returns and all verification and review bug loops are clean.

The coordinator dispatches, waits for results, evaluates the returned summary against the completion criterion, and dispatches the next stage. The coordinator does not perform stage work or verification commands itself.

---

## Stage 1: grill-with-docs

**Goal:** Sharpen the plan or design through relentless questioning of the design itself. Produce ADR and glossary edits.

**Subagent brief must include:**
- Instruction to load and follow `grill-with-docs` (and `grilling`, `domain-modeling` as needed).
- The user's feature request, bug description, or plan.
- Relevant codebase context (recent changes, affected modules).
- Instruction to create ADRs and glossary entries in the project docs structure.
- The worktree absolute path (if assigned) and the instruction to run all shell commands from that directory.
- Instruction to report: artifact paths created, assumptions/defaults adopted, unresolved questions, and completion status.

**Completion criterion (from subagent summary):** ADRs and glossary entries exist on disk; plan/design interrogated and clarified. Two cases when the subagent reports unresolved questions:
- **Artifacts exist** — treat Stage 1 as complete: adopt the subagent's recommended defaults, record assumptions, pass them into Stage 2, and advance. Do not re-dispatch for unanswered questions.
- **No artifacts written** (the subagent returned a plan/questions but touched nothing on disk) — do NOT stall the pipeline to ask the user; the coordinator MUST NOT ask questions to unblock a stage. Record the recommended defaults as assumptions and RE-DISPATCH Stage 1 with those decisions baked into the brief so the subagent actually produces the ADR/glossary/design-note artifacts. Re-dispatch is required here, not optional.

---

## Stage 2: to-spec

**Goal:** Synthesize conversation and codebase understanding into a formal spec. Publish to the issue tracker with `ready-for-agent` label.

**Subagent brief must include:**
- Instruction to load and follow `to-spec`.
- Full Stage 1 output (ADR paths, glossary paths, refined design, assumptions).
- The user's original request.
- Issue tracker name and `ready-for-agent` label.
- The `to-spec` template sections: Problem Statement, Solution, User Stories, Implementation Decisions, Testing Decisions, Out of Scope, Further Notes.
- **No user interviews** — synthesize only.
- Instruction to publish the spec and report its URL/path. If no tracker tool is available, write to a local scratch directory and report the exact path.
- Instruction to self-verify the published artifact resolves (`gh issue view <id>` or file exists) before reporting.

**Completion criterion (from subagent summary):** Spec published (tracker or scratch) and verified URL/path reported.

---

## Stage 3: to-tickets

**Goal:** Break the spec into tracer-bullet vertical-slice tickets with blocking edges. Publish blockers first.

**Subagent brief must include:**
- Instruction to load and follow `to-tickets`.
- Spec from Stage 2 (full text or verified URL/path).
- Issue tracker configuration.
- `to-tickets` rules: vertical slices, blocking edges, expand-contract for wide refactors.
- Instruction to sweep the tracker for existing tickets already covering the spec items before creating any, and to wire or repair `blockedBy` edges on those instead of publishing duplicates.
- Instruction to publish tickets in dependency order and report all ticket IDs/paths.
- Instruction to self-verify every reported ticket ID/path resolves before reporting.

**Completion criterion (from subagent summary):** All tickets published with blocking edges resolved; verified ticket IDs/paths reported.

---

## Stage 4: implement

**Goal:** Implement each ticket on a feature branch off main. Commit per ticket.

**Subagent brief must include:**
- Instruction to load and follow `implement` (and `tdd` at pre-agreed seams as applicable).
- Ticket list from Stage 3 (IDs, descriptions, dependency order).
- Feature branch name (derived from ticket slug or feature name).
- Worktree absolute path; every shell command runs from that path.
- Branch discipline: never commit directly to main; use `<type>/<slug>` naming.
- Conditional CHANGELOG.md requirement: add an `[Unreleased]` entry only if the repo already has a CHANGELOG.md; never create one just to satisfy the pipeline.
- Explicit ban on review and global skill mutation: implementers must not load review skills, perform an inline self-review, or invoke skill-management tools during implementation; report improvement candidates for the retro stage instead.
- Instruction to run typechecking and tests regularly; commit at completion of each ticket.
- Instruction to report: branch name, commit SHAs per ticket, test results, files changed, any blockers.

**Parallel implement dispatch:** If tickets are independent (no blocking edges between them), dispatch multiple implement subagents in parallel, one per ticket. Parallel implement subagents share one worktree — each brief must require serializing `git add`/`git commit` (e.g., retry on index lock) because index mutations race.

**Completion criterion (from subagent summary):** All tickets implemented and committed on a feature branch; branch name and commit SHAs reported.

---

## Stage 5: verify

**Goal:** Prove the implemented change actually works: it builds, runs, and satisfies every acceptance criterion in the real environment. Use any tools the verifying agent has — shell, file tools, browser/HTTP clients, GUI interaction, logs, databases. This stage observes behaviour; static conformance is Stage 6.

**Subagent brief must include:**
- Instruction to load and follow `verify`.
- Branch name, commit SHAs from Stage 4, and worktree absolute path; all shell commands run from that path.
- Spec from Stage 2 (verified URL/path) and acceptance criteria from Stage 3 tickets, including explicitly forbidden behaviour.
- The repo's canonical build, typecheck, lint, and test commands (from AGENTS.md, README, or CI config).
- Instruction to exercise each acceptance criterion against the running software, not just the test suite: CLI, HTTP endpoint, UI, or file output as appropriate; use logs/captures when visual or state evidence matters.
- Instruction to report, per criterion: PASS / FAIL / BLOCKED with the exact command or action, exit code or observed output, and artifact path where relevant. A bare "tests passed" is not evidence.
- Instruction NOT to edit code in this stage; failures route back through earlier stages.
- The loop-back routing table and the two-iteration limit from the `verify` skill.

**Completion criterion (from subagent summary):** Every acceptance criterion has PASS with concrete evidence, no blocking FAIL remains, and the branch/commit under test is named. BLOCKED items are reported with the environment limitation, not claimed as PASS.

**Failure routing:** FAIL routes back to the earliest wrong earlier skill — `grill-with-docs` (design assumption), `to-spec` (criteria wrong/stale), `to-tickets` (behaviour unimplemented and unticketed), or `implement` (code defect against a correct spec). After the rework, re-run Stage 5 before Stage 6.

---

## Stage 6: code-review

**Goal:** Two-axis review (Standards + Spec) of the diff between the feature branch and main.

**Subagent brief must include:**
- Instruction to load and follow `code-review`.
- Verify PASS report from Stage 5 (criteria evidence and commit under test).
- Feature branch name and fixed point (`main` or merge-base).
- Spec from Stage 2 (verified URL/path).
- Instruction to spawn two parallel sub-agents (Standards and Spec), validate each report, aggregate without merging. If your agent cannot spawn nested subagents, use two isolated one-shot agent processes seeded with the review prompt and run from the worktree; check each exit code and validate each report before aggregating. Never silently downgrade to an inline self-review.
- List of standards-source files (CODING_STANDARDS.md, CONTRIBUTING.md, AGENTS.md, etc.) and the smell baseline.
- Worktree absolute path and `workdir` instruction.

**Completion criterion (from subagent summary):** Two-axis report delivered with total findings per axis and worst issue per axis.

---

## Bug loop: verify and code-review findings → earlier skills

**Goal:** When verification or review finds a blocking defect, route back to the earliest earlier skill whose output is wrong, rework, then re-run verification and review before retro.

**When to loop:** After Stage 5 or Stage 6 returns. A blocking bug is: (verify) an acceptance criterion FAILS, spec-forbidden behaviour is observed, or the artifact does not build or run; (Spec axis) spec-required behaviour missing/partial/wrong or acceptance criterion unimplemented; (Standards axis) a documented-standard breach that blocks merge (not a baseline smell).

If no blocking bugs, proceed to Stage 7.

**Routing (earliest wrong skill wins):**
- **To `grill-with-docs`** when a design/ADR assumption contradicts observed behaviour and no spec change resolves it. Re-run Stages 1 → 2 → 3 → 4 → 5.
- **To `to-spec`** when acceptance criteria or the spec are wrong, stale, or missing. Re-run Stages 2 → 3 → 4 → 5.
- **To `to-tickets`** when valid behaviour has no covering ticket, or a standards hard violation needs a new work slice. Re-run Stages 3 → 4 → 5.
- **To `implement`** when the spec is correct and the code is defective. Re-run Stages 4 → 5.
- After a clean Stage 5, re-run Stage 6 if the rework changed the diff under review.

**Loop limit:** Each full cycle (earlier skill → implement → verify → code-review) counts as one iteration. After two full iterations without clean verification and review, stop and report in the final summary; do not wait for user input.

**CHANGELOG:** Bug fixes discovered through this loop require a CHANGELOG.md `[Unreleased]` entry when the final implementation is committed.

---

## Stage 7: retro

**Goal:** Conduct a retrospective on the session. Suggest improvements to the agent's environment.

**Subagent brief must include:**
- Instruction to load and follow `retro` (and `writing-for-agents` for style).
- Summary of all prior stages: what was built, succeeded, failed, assumptions made, bug-loop iterations.
- Instruction to read session/log artifacts as available, look for candidates across navigation, automated checks, coding standards, global AGENTS.md, tool economy, no-ops, information access.
- Worktree absolute path if relevant.

**Completion criterion (from subagent summary):** Retrospective presented with candidates ordered by severity.

---

## Stage 8: closeout (post-retro)

**Goal:** After retro and all implementation/review work is complete, close pipeline issues, land changes on the remote, and open a well-formed PR. Retro is not the end of the pipeline.

Dispatch as its own subagent after Stage 7 returns. The coordinator does not load `pr`, `github`, or `triage` itself; the subagent does.

**Subagent brief must include:**
- Instruction to load `github`, `pr`, and `triage` (for issue-resolution comment wording).
- Complete list of spec and ticket issue IDs / scratch paths from Stages 2 and 3, feature branch name, any bug-loop follow-up branches, and worktree absolute path.
- Remote name and base branch (default `origin`, `main`).
- Requirement that every remote claim be backed by a fresh `gh`/`git` read.

**Stale-issue audit (before numbered steps).** List open issues with the pipeline tracker label (`gh issue list --state open --label ready-for-agent`). For each, verify against actual repo state (`gh issue view <id>`, `git log`, source files, ADRs) that acceptance criteria were delivered. Close delivered ones per step 1; leave undelivered ones open and report why.

**Steps (executed by subagent):**
1. **Close issues properly.** For each pipeline issue, `gh issue view <id> --comments`, confirm delivery against repo state (not subagent self-report or tracker label), close with a resolution comment linking the implementing commit/PR. Put `Closes #<id>` in PR body. Prefix tracker comments with triage disclaimer (`> *This was generated by AI during triage.*`). If an issue cannot legitimately close, leave open and report why. Until merge auto-close, report as *pending auto-close on merge*, not `CLOSED`.
2. **Stage and commit everything.** In worktree, inspect `git status --short`; confirm build output and `.worktree/` ignored; `git add -A`; commit remaining changes with conventional commit; confirm `git status --porcelain` empty.
3. **Push to remote.** `git push -u <remote> <branch>`; verify upstream with `git branch -vv` and `gh`. Never claim push without verification.
4. **Open PR with `pr`.** Sweep `gh pr list --search` for duplicates; `gh pr create` with `pr` template: `## Summary`, `## Evidence` (**Before** / **After**), `## Merge Danger` (**Door**, **Blast Radius**). Include `Closes #<id>` lines. Verify with `gh pr view` and report URL.
5. **Retire worktree (post-merge only).** After PR merges to `main` on remote and local `main` fast-forwarded, remove/prune worktree and delete local branch per worktree lifecycle.

**Completion criterion (from subagent summary):** Every pipeline issue confirmed `CLOSED` or explicitly pending auto-close on merge with reason; working tree clean; branch pushed with upstream tracking verified; PR exists with `pr`-template body and verified URL. Or, for direct-merge variant, all direct-merge verification checks pass.

**Direct-merge variant (no PR).** When the original request asks to land directly on `main`: skip PR; subagent checks out `main` in root worktree, merges feature branch (ff-only when possible, else resolve conflicts), pushes `main`, deletes feature branch, removes/prunes worktree. Subagent verifies: `git worktree list` root only; `git branch -a` only `main`; `git ls-remote --heads origin` only `refs/heads/main`; `git rev-parse main origin/main` same SHA.
