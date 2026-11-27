# Bundled Skills Catalog

This repository contains **48 skills** in the portable
`skills/<name>/SKILL.md` layout. Every frontmatter was parsed and every
local `references/`, `templates/`, `scripts/`, and `agents/` link was
verified to exist at packaging time. All skills are cross-platform,
and their prose names capabilities rather than vendor-specific tools.

| Skill path | Name | Description |
|---|---|---|
| `skills/ask-matt` | `ask-matt` | Ask which skill or flow fits your situation. A router over the skills in this repo. |
| `skills/chief-of-staff` | `chief-of-staff` | Delegate the work to fresh subagents and remember what it taught you in a dated wiki, so the next session picks up the thread. |
| `skills/claude-handoff` | `claude-handoff` | Hand the current conversation off to a fresh background agent that picks up the work immediately. |
| `skills/code-review` | `code-review` | Review the changes since a fixed point (commit, branch, tag, or merge-base) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/spec asked for?). Runs both reviews in parallel sub-agents and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\". |
| `skills/codebase-design` | `codebase-design` | Shared vocabulary for designing deep modules. Use when the user wants to design or improve a module's interface, find deepening opportunities, decide where a seam goes, make code more testable or AI-navigable, or when another skill needs the deep-module vocabulary. |
| `skills/codebase-inspection` | `codebase-inspection` | Inspect codebases w/ pygount: LOC, languages, ratios. |
| `skills/diagnosing-bugs` | `diagnosing-bugs` | Diagnosis loop for hard bugs and performance regressions. Use when the user says "diagnose"/"debug this", or reports something broken/throwing/failing/slow. |
| `skills/domain-modeling` | `domain-modeling` | Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR. |
| `skills/git-guardrails-claude-code` | `git-guardrails-claude-code` | Set up Claude Code hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. Use when user wants to prevent destructive git operations, add git safety hooks, or block git push/reset in Claude Code. |
| `skills/github` | `github` | GitHub via gh CLI: PRs, issues, reviews, repos, auth. |
| `skills/grill-me` | `grill-me` | Adversarial plan interview before implementation. |
| `skills/grill-with-docs` | `grill-with-docs` | A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go. |
| `skills/grilling` | `grilling` | Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases. |
| `skills/handoff` | `handoff` | Compact the current conversation into a handoff document for another agent to pick up. |
| `skills/implement` | `implement` | Implement a piece of work based on a spec or set of tickets. |
| `skills/implement-spec` | `implement-spec` | Implement the result of /to-spec and /to-tickets in code. |
| `skills/improve-codebase-architecture` | `improve-codebase-architecture` | Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick. |
| `skills/loop-me` | `loop-me` | Grill me about specs for the workflows I want to build, within this workspace. |
| `skills/migrate-to-shoehorn` | `migrate-to-shoehorn` | Migrate test files from `as` type assertions to @total-typescript/shoehorn. Use when user mentions shoehorn, wants to replace `as` in tests, or needs partial test data. |
| `skills/pr` | `pr` | Use when writing a PR body. |
| `skills/prototype` | `prototype` | Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like. |
| `skills/requesting-code-review` | `requesting-code-review` | Pre-commit review: security scan, quality gates, auto-fix. |
| `skills/research` | `research` | Use when a topic needs researching or existing research notes need correcting; delegates primary-source reading to a background agent and writes a cited Markdown note. |
| `skills/retro` | `retro` | Conduct a retrospective on a coding session. |
| `skills/scaffold-exercises` | `scaffold-exercises` | Create exercise directory structures with sections, problems, solutions, and explainers that pass linting. Use when user wants to scaffold exercises, create exercise stubs, or set up a new course section. |
| `skills/setup-matt-pocock-skills` | `setup-matt-pocock-skills` | Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills. |
| `skills/setup-pre-commit` | `setup-pre-commit` | Set up Husky pre-commit hooks with lint-staged (Prettier), type checking, and tests in the current repo. Use when user wants to add pre-commit hooks, set up Husky, configure lint-staged, or add commit-time formatting/typechecking/testing. |
| `skills/setup-ts-deep-modules` | `setup-ts-deep-modules` | Wire dependency-cruiser into a TypeScript repo so each package is a deep module, with implementation hidden in subfolders and reachable only through its entry-point files. User-invoked. |
| `skills/simplify-code` | `simplify-code` | Parallel 4-agent cleanup of recent code changes. |
| `skills/software-factory` | `software-factory` | Shared language for designing a software factory: the tasks it runs and the services it plugs into. |
| `skills/spike` | `spike` | Throwaway experiments to validate an idea before build. |
| `skills/systematic-debugging` | `systematic-debugging` | 4-phase root cause debugging: understand bugs before fixing. |
| `skills/tdd` | `tdd` | Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests. |
| `skills/teach` | `teach` | Teach the user a new skill or concept, within this workspace. |
| `skills/test-driven-development` | `test-driven-development` | TDD: enforce RED-GREEN-REFACTOR, tests before code. |
| `skills/to-questionnaire` | `to-questionnaire` | Turn a decision you can't fully answer into a questionnaire for someone else to fill in. |
| `skills/to-spec` | `to-spec` | Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. |
| `skills/to-tickets` | `to-tickets` | Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). |
| `skills/triage` | `triage` | Move issues and external PRs through a state machine of triage roles, categorise, verify, grill if needed, and write agent-ready briefs. |
| `skills/verify` | `verify` | Verify that implemented code works as intended. |
| `skills/wait-what` | `wait-what` | Stop. That last message did not land: re-pitch it. |
| `skills/wayfinder` | `wayfinder` | Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear. |
| `skills/wizard` | `wizard` | Generate an interactive bash wizard that walks a human through steps only they can perform. Use when provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover. Don't invoke this for steps the agent can perform itself. |
| `skills/workflow-authoring` | `workflow-authoring` | Coordinate mattpocock pipelines; all work delegated to subagents. |
| `skills/writing-beats` | `writing-beats` | Writing, exploit; assemble raw material into a journey of beats, grounding each term before a beat leans on it. |
| `skills/writing-for-agents` | `writing-for-agents` | Writing documents for agents. Use when creating or editing skills, or modifying AGENTS.md or CLAUDE.md. |
| `skills/writing-fragments` | `writing-fragments` | Writing, explore: mine raw fragments, no structure yet. |
| `skills/writing-shape` | `writing-shape` | Writing, exploit: shape raw material into an article, paragraph by paragraph. |

## Pipeline stage map

| Stage | Skill |
|---|---|
| 1 — interrogate plan | `grill-with-docs` (+ `grilling`, `domain-modeling`) |
| 2 — spec | `to-spec` |
| 3 — tickets | `to-tickets` |
| 4 — implement | `implement` (+ `tdd`) |
| 5 — verify | `verify` |
| 6 — review | `code-review` |
| 7 — retro | `retro` (+ `writing-for-agents`) |
| 8 — closeout | `github`, `pr`, `triage` |
| setup | `setup-matt-pocock-skills` |
