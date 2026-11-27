# workflow-authoring

A reusable agent skill that coordinates a seven-stage mattpocock pipeline —
grill-with-docs → to-spec → to-tickets → implement → code-review → retro →
closeout — with every stage delegated to its own subagent. The coordinator only
dispatches, reads returned summaries, decides the next stage, and reports the
outcome; it never touches project files, runs commands, loads stage skill
bodies, or verifies artifacts itself.

The skill is a portable `SKILL.md` package: install it with any Agent
Skills-compatible installer, no custom install script required.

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

Hermes Agent users can also install the skill directly from its raw URL:

```bash
hermes skills install https://raw.githubusercontent.com/Aeode/workflow-authoring/main/skills/workflow-authoring/SKILL.md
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
  <35 companion skills>/     # stages, setup, and support skills
README.md
CATALOG.md                   # full list of bundled skills
```

All 36 skills sit at `skills/<name>/SKILL.md`, the neutral layout that generic
installers discover. `CATALOG.md` lists each one.

## Requirements

- An agent with subagent delegation (`delegate_task` in Hermes Agent).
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
| 5 — review | `code-review` | Two-axis Standards + Spec report |
| bug loop | `to-spec` / `to-tickets` | Re-implement and re-review until clean (max 2 cycles) |
| 6 — retro | `retro` (+ `writing-for-agents`) | Candidates ordered by severity |
| 7 — closeout | `github`, `pr`, `triage` | Issues closed/pending-auto-close, branch pushed, PR verified |

Full briefs are in `skills/workflow-authoring/references/stages.md`; the
verification checklist is in `references/gates.md`.
