# Bundled Skills Catalog

This bundle contains **36 skills** copied verbatim from a Hermes Agent
installation. All `SKILL.md` frontmatter and local `references/`, `templates/`,
and `scripts/` links were validated at packaging time.

| Category / Skill | Name | Description |
|---|---|---|
| `mattpocock/ask-matt` | `ask-matt` | Ask which skill or flow fits your situation. A router over the skills in this repo. |
| `mattpocock/code-review` | `code-review` | Review the changes since a fixed point (commit, branch, tag, or merge-base) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/spec asked for?). Runs both reviews in parallel sub-agents and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\". |
| `mattpocock/codebase-design` | `codebase-design` | Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary. |
| `mattpocock/diagnosing-bugs` | `diagnosing-bugs` | Diagnosis loop for hard bugs and performance regressions. Use when the user says "diagnose"/"debug this", or reports something broken/throwing/failing/slow. |
| `mattpocock/domain-modeling` | `domain-modeling` | Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR. |
| `mattpocock/grill-me` | `grill-me` | Adversarial plan interview before implementation. |
| `mattpocock/grill-with-docs` | `grill-with-docs` | A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. |
| `mattpocock/grilling` | `grilling` | Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases. |
| `mattpocock/handoff` | `handoff` | Compact the current conversation into a handoff document for another agent to pick up. |
| `mattpocock/implement` | `implement` | Implement a piece of work based on a spec or set of tickets. |
| `mattpocock/implement-spec` | `implement-spec` | Implement the result of /to-spec and /to-tickets in code. |
| `mattpocock/improve-codebase-architecture` | `improve-codebase-architecture` | Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick. |
| `mattpocock/pr` | `pr` | Use when writing a PR body. |
| `mattpocock/prototype` | `prototype` | Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like. |
| `mattpocock/research` | `research` | Use when a topic needs researching or existing research notes need correcting; delegates primary-source reading to a background agent and writes a cited Markdown note. |
| `mattpocock/retro` | `retro` | Conduct a retrospective on a coding session. |
| `mattpocock/setup-matt-pocock-skills` | `setup-matt-pocock-skills` | Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills. |
| `mattpocock/tdd` | `tdd` | Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests. |
| `mattpocock/teach` | `teach` | Teach the user a new skill or concept, within this workspace. |
| `mattpocock/to-questionnaire` | `to-questionnaire` | Turn a decision you can't fully answer into a questionnaire for someone else to fill in. |
| `mattpocock/to-spec` | `to-spec` | Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. |
| `mattpocock/to-tickets` | `to-tickets` | Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). |
| `mattpocock/triage` | `triage` | Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs. |
| `mattpocock/wait-what` | `wait-what` | Stop. That last message did not land: re-pitch it. |
| `mattpocock/wayfinder` | `wayfinder` | Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear. |
| `mattpocock/wizard` | `wizard` | Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself. |
| `mattpocock/writing-for-agents` | `writing-for-agents` | Writing documents for agents. Use when creating or editing skills, or modifying AGENTS.md or CLAUDE.md. |
| `software-development/codebase-inspection` | `codebase-inspection` | Inspect codebases w/ pygount: LOC, languages, ratios. |
| `software-development/github` | `github` | GitHub via gh CLI: PRs, issues, reviews, repos, auth. |
| `software-development/linux-wayland-gui` | `linux-wayland-gui` | Build and verify C++ GUI applications that run on Wayland. |
| `software-development/requesting-code-review` | `requesting-code-review` | Pre-commit review: security scan, quality gates, auto-fix. |
| `software-development/simplify-code` | `simplify-code` | Parallel 4-agent cleanup of recent code changes. |
| `software-development/spike` | `spike` | Throwaway experiments to validate an idea before build. |
| `software-development/systematic-debugging` | `systematic-debugging` | 4-phase root cause debugging: understand bugs before fixing. |
| `software-development/test-driven-development` | `test-driven-development` | TDD: enforce RED-GREEN-REFACTOR, tests before code. |
| `software-development/workflow-authoring` | `workflow-authoring` | Coordinate mattpocock pipelines; all work delegated to subagents. |

## Stage map

| Stage | Skill |
|---|---|
| 1 — Interrogate plan | `grill-with-docs` (+ `grilling`, `domain-modeling`) |
| 2 — Spec | `to-spec` |
| 3 — Tickets | `to-tickets` |
| 4 — Implement | `implement` (+ `tdd`) |
| 5 — Review | `code-review` |
| 6 — Retro | `retro` (+ `writing-for-agents`) |
| 7 — Closeout | `github`, `pr`, `triage` |
| Setup | `setup-matt-pocock-skills` |
