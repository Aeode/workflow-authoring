# workflow-authoring

A Hermes Agent coordinator skill that runs a seven-stage mattpocock pipeline —
grill-with-docs → to-spec → to-tickets → implement → code-review → retro →
closeout — with **every stage delegated to its own subagent**. The coordinator
only dispatches, reads returned summaries, decides the next stage, and reports
the outcome; it never touches project files, runs commands, loads stage skill
bodies, or verifies artifacts itself.

Multiple pipelines can run in parallel, each isolated in its own git worktree
under `.worktree/`.

## Why this exists

Subagents run in their own context windows. Doing stage work in the coordinating
session defeats that isolation and burns the main token budget on transient
stage context. This skill encodes the strict coordinator role, the per-stage
briefs and completion criteria, worktree lifecycle, the review bug-loop,
quality gates, and the pitfalls learned from running these pipelines.

## What's in this repository

| Path | Contents |
|---|---|
| `skills/software-development/workflow-authoring/` | The coordinator skill: `SKILL.md` plus 5 reference files (`stages.md`, `pipelines.md`, `rules.md`, `gates.md`, `proactive-skills.md`) |
| `skills/mattpocock/` | All 27 mattpocock skills — the seven stages, support skills, and the setup skill |
| `skills/software-development/` | `github`, `codebase-inspection`, `requesting-code-review`, `simplify-code`, `spike`, `systematic-debugging`, `test-driven-development`, `linux-wayland-gui` |
| `CATALOG.md` | Full list of all 36 bundled skills with descriptions and the stage map |
| `install.sh` | Installer that copies the bundle into your Hermes skills directory |

All files are copied verbatim from an installed Hermes Agent distribution. At
packaging time every `SKILL.md` frontmatter was parsed and every local
`references/`, `templates/`, and `scripts/` link was checked to exist (0 errors
across 111 files).

## Requirements

- Hermes Agent with `delegate_task` available to the coordinating profile.
- The seven stage skills plus `github`/`pr`/`triage` and `setup-matt-pocock-skills`
  — all bundled here.
- `git` ≥ 2.5 (worktree support) and a configured remote with push access.
- `gh` CLI authenticated (`gh auth status`) for GitHub-hosted trackers. Without
  it the pipeline falls back to local spec/ticket files in the Hermes scratch
  directory and reports the blocker instead of inventing remote IDs.
- `.worktree/` in `.gitignore` (`git check-ignore -q -- .worktree/`).

## Install

```bash
git clone https://github.com/Aeode/workflow-authoring.git
cd workflow-authoring
./install.sh
```

`install.sh` copies every skill directory into `${HERMES_HOME:-$HOME/.hermes}/skills/`,
preserving category layout. Options:

```bash
./install.sh --dry-run              # show what would be copied
HERMES_HOME=/path/to/hermes ./install.sh
./install.sh --force                # overwrite existing skill directories
```

Restart Hermes after installing — the skill loader is initialized at session
start and will not see newly installed skills until then.

Manual install is just as valid:

```bash
cp -R skills/* "$HOME/.hermes/skills/"
```

## Use

Mention the skill in a request, e.g.:

> Use workflow-authoring to build <feature> end to end.

The coordinator will dispatch one subagent per stage, passing a complete,
self-contained brief (worktree path, upstream stage artifacts, completion
criterion) and advance only when the returned summary carries the stage's
evidence. It runs autonomously: assumptions are recorded rather than turning
into questions, and blockers appear in the final report.

### Pipeline at a glance

| Stage | Skill | Completion evidence |
|---|---|---|
| 1 | `grill-with-docs` | ADRs/glossary on disk; plan interrogated and clarified |
| 2 | `to-spec` | Spec published and URL/path verified |
| 3 | `to-tickets` | Tickets published with `blockedBy` edges; IDs verified |
| 4 | `implement` | Commits on a feature branch (never `main`); SHAs and test results |
| 5 | `code-review` | Two-axis (Standards + Spec) report |
| bug loop | `to-spec`/`to-tickets` | Re-implement and re-review until clean (max 2 cycles) |
| 6 | `retro` | Candidates ordered by severity |
| 7 | `github`, `pr`, `triage` | Issues closed/pending-auto-close, branch pushed, PR verified |

See `skills/software-development/workflow-authoring/references/stages.md` for
the full briefs and `references/gates.md` for the verification checklist.

## License

MIT — see [LICENSE](LICENSE). The bundled skills retain their original
frontmatter and authorship metadata.
