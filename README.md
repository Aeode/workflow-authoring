# workflow-authoring

A reusable agent skill that coordinates an eight-stage mattpocock pipeline —
grill-with-docs → to-spec → to-tickets → implement → verify → code-review →
retro → closeout — with every stage delegated to its own subagent. The
coordinator only dispatches, reads returned summaries, decides the next stage,
and reports the outcome; it never touches project files, runs commands, loads
stage skill bodies, or verifies artifacts itself.

The `verify` stage proves the change builds, runs, and meets every acceptance
criterion using whatever tools the agent has. On failure it routes back to the
earliest wrong earlier skill — design, spec, tickets, or implementation — and
re-runs verification after the rework, before code-review.

The skill is a portable `SKILL.md` package: install it with any Agent
Skills-compatible installer, no custom install script required.

## Agent-neutral by design

The coordinator never names a vendor-specific tool. It asks for capabilities:

- **Subagents** — use your platform's task/delegation tool (Claude Code Task,
  Codex spawn, Hermes `delegate_task`, or equivalent).
- **Skills** — load sibling skills with your own skill loader.
- **Shell and files** — use your agent's shell and file tools.
- **Scratch space** — use a local scratch directory (your OS temp dir), not a
  vendor-specific cache path.

Tool names in example snippets are illustrative pseudocode, not requirements.
Frontmatter fields such as `metadata.hermes` are inert metadata that other
agents ignore; keep or strip them as you like.

## Install

```bash
npx skills add https://github.com/Aeode/workflow-authoring --skill workflow-authoring
```

That copies the skill directory, including its `references/`, into whichever
agent skill directories the CLI detects (`.claude/skills/`, `.cursor/skills/`,
`.agents/skills/`, and so on). Install every bundled skill instead with:

```bash
npx skills add https://github.com/Aeode/workflow-authoring --all
```

Or just copy the directory into your agent's skills folder. Restart the agent
after installing so its skill loader picks up the new skill.

## Repository layout

```
skills/
  workflow-authoring/        # the coordinator skill
    SKILL.md
    references/
      stages.md              # per-stage briefs and completion criteria
      pipelines.md           # worktrees, parallelism, execution rules
      rules.md               # strict coordinator MAY/MUST rules
      gates.md               # quality gates and verification checklist
      proactive-skills.md    # support skills subagents should load
  <47 companion skills>/     # stages, setup, and support skills
README.md
CATALOG.md                   # full list of bundled skills
```

All 48 skills sit at `skills/<name>/SKILL.md`, the neutral layout that generic
installers discover. `CATALOG.md` lists each one. The set includes the complete
`mattpocock/skills` catalog plus the supporting skills the autonomous pipeline
needs.

## Requirements

- An agent that can spawn subagents with isolated contexts, and a way to load
  sibling skills.
- The stage skills, `github`/`pr`/`triage`, and `setup-matt-pocock-skills` —
  all bundled in this repository.
- `git` ≥ 2.5 for worktrees and a configured remote with push access.
- `gh` CLI authenticated (`gh auth status`) for GitHub-hosted trackers. Without
  it the pipeline falls back to local spec/ticket files in the scratch
  directory and reports the blocker instead of inventing remote IDs.
- `.worktree/` in `.gitignore` (`git check-ignore -q -- .worktree/`).

## Use

> Use workflow-authoring to build <feature> end to end.

The coordinator dispatches one subagent per stage, passes a complete,
self-contained brief (worktree path, upstream artifacts, completion criterion),
and advances only when the returned summary carries the stage's evidence. It
runs autonomously: assumptions are recorded rather than turned into questions,
and blockers appear in the final report.

| Stage | Skill | Completion evidence |
|---|---|---|
| 1 — interrogate plan | `grill-with-docs` (+ `grilling`, `domain-modeling`) | ADRs/glossary on disk; plan clarified |
| 2 — spec | `to-spec` | Spec published and URL/path verified |
| 3 — tickets | `to-tickets` | Tickets published with `blockedBy` edges; IDs verified |
| 4 — implement | `implement` (+ `tdd`) | Commits on a feature branch, never `main` |
| 5 — verify | `verify` | Every acceptance criterion PASS with command/exit-code evidence |
| 6 — review | `code-review` | Two-axis Standards + Spec report |
| bug loop | `verify` / `code-review` | FAIL routes back to the earliest wrong skill; re-verify and re-review (max 2 cycles) |
| 7 — retro | `retro` (+ `writing-for-agents`) | Candidates ordered by severity |
| 8 — closeout | `github`, `pr`, `triage` | Issues closed/pending-auto-close, branch pushed, PR verified |

Full briefs are in `skills/workflow-authoring/references/stages.md`; the
verification checklist is in `references/gates.md`.
