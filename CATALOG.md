# Bundled Skills Catalog

This repository contains **36 skills** in the portable
`skills/<name>/SKILL.md` layout. Every frontmatter was parsed and every
local `references/`, `templates/`, and `scripts/` link was verified to
exist at packaging time.

| Skill path | Name | Description |
|---|---|---|
| `skills/ask-matt` | `ask-matt` | Ask which skill or flow fits your situation. A router over the skills in this repo. |
| `skills/code-review` | `code-review` | Review the changes since a fixed point (commit, branch, tag, or merge-base) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/spec asked for?). Runs both reviews in parallel sub-agents and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\". |
| `skills/codebase-design` | `codebase-design` | Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary. |
| `skills/codebase-inspection` | `codebase-inspection` | Inspect codebases w/ pygount: LOC, languages, ratios. |
| `skills/diagnosing-bugs` | `diagnosing-bugs` | Diagnosis loop for hard bugs and performance regressions. Use when the user says "diagnose"/"debug this", or reports something broken/throwing/failing/slow. |
| `skills/domain-modeling` | `domain-modeling` | Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR. |
| `skills/github` | `github` | GitHub via gh CLI: PRs, issues, reviews, repos, auth. |
| `skills/grill-me` | `grill-me` | Adversarial plan interview before implementation. |
| `skills/grill-with-docs` | `grill-with-docs` | A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. |
| `skills/grilling` | `grilling` | Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases. |
| `skills/handoff` | `handoff` | Compact the current conversation into a handoff document for another agent to pick up. |
| `skills/implement` | `implement` | Implement a piece of work based on a spec or set of tickets. |
| `skills/implement-spec` | `implement-spec` | Implement the result of /to-spec and /to-tickets in code. |
| `skills/improve-codebase-architecture` | `improve-codebase-architecture` | Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick. |
| `skills/linux-wayland-gui` | `linux-wayland-gui` | Build and verify C++ GUI applications that run on Wayland. |
| `skills/pr` | `pr` | Use when writing a PR body. |
| `skills/prototype` | `prototype` | Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like. |
| `skills/requesting-code-review` | `requesting-code-review` | Pre-commit review: security scan, quality gates, auto-fix. |
| `skills/research` | `research` | Use when a topic needs researching or existing research notes need correcting; delegates primary-source reading to a background agent and writes a cited Markdown note. |
| `skills/retro` | `retro` | Conduct a retrospective on a coding session. |
| `skills/setup-matt-pocock-skills` | `setup-matt-pocock-skills` | Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills. |
| `skills/simplify-code` | `simplify-code` | Parallel 4-agent cleanup of recent code changes. |
| `skills/spike` | `spike` | Throwaway experiments to validate an idea before build. |
| `skills/systematic-debugging` | `systematic-debugging` | 4-phase root cause debugging: understand bugs before fixing. |
| `skills/tdd` | `tdd` | Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests. |
| `skills/teach` | `teach` | Teach the user a new skill or concept, within this workspace. |
| `skills/test-driven-development` | `test-driven-development` | TDD: enforce RED-GREEN-REFACTOR, tests before code. |
| `skills/to-questionnaire` | `to-questionnaire` | Turn a decision you can't fully answer into a questionnaire for someone else to fill in. |
| `skills/to-spec` | `to-spec` | Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. |
| `skills/to-tickets` | `to-tickets` | Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). |
| `skills/triage` | `triage` | Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs. |
| `skills/wait-what` | `wait-what` | Stop. That last message did not land: re-pitch it. |
| `skills/wayfinder` | `wayfinder` | Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear. |
| `skills/wizard` | `wizard` | Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself. |
| `skills/workflow-authoring` | `workflow-authoring` | Coordinate mattpocock pipelines; all work delegated to subagents. |
| `skills/writing-for-agents` | `writing-for-agents` | Writing documents for agents. Use when creating or editing skills, or modifying AGENTS.md or CLAUDE.md. |

## Pipeline stage map

| Stage | Skill |
|---|---|
| 1 — interrogate plan | `grill-with-docs` (+ `grilling`, `domain-modeling`) |
| 2 — spec | `to-spec` |
| 3 — tickets | `to-tickets` |
| 4 — implement | `implement` (+ `tdd`) |
| 5 — review | `code-review` |
| 6 — retro | `retro` (+ `writing-for-agents`) |
| 7 — closeout | `github`, `pr`, `triage` |
| setup | `setup-matt-pocock-skills` |
