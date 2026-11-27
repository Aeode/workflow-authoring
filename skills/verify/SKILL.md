---
name: verify
description: Verify that implemented code works as intended.
version: 0.1.0
author: Aeode, Hermes Agent
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [verification, testing, qa, pipeline, runtime]
    related_skills: [implement, code-review, to-spec, to-tickets, grill-with-docs, tdd]
---

# Verify Skill

Prove that an implemented change actually works: that it builds, runs, and
satisfies every acceptance criterion in the real environment. Use any tools
your agent has — shell, file tools, browser or HTTP clients, GUI interaction,
logs, databases, API clients. This stage observes behaviour. Static conformance
to the spec and standards belongs to `code-review`, not here.

## When to Use

- After `implement` finishes a slice or the whole feature, before `code-review`.
- After any re-implementation triggered by a verification or review bug loop.
- Don't use for: writing the tests themselves (`tdd`), static review
  (`code-review`), spec authoring (`to-spec`), or one-off reads.

## Prerequisites

- An implemented change on a known branch with known commit SHAs.
- The spec and ticket acceptance criteria, including explicitly forbidden
  behaviour, available to the verifier.
- The repo's canonical build, typecheck, lint, and test commands (from
  AGENTS.md, README, or CI config).
- Some way to execute the software and observe its output or side effects.

## Procedure

1. **Establish the baseline.** Identify the branch and commit under test,
   confirm the working tree state, and record the worktree or project path.
2. **Build from scratch** with the repo's canonical command. Confirm the
   artifact exists and was actually refreshed — a green build step alone is
   not proof that the program compiles or runs.
3. **Run the repo's own checks** — formatter check, lint, typecheck, unit and
   integration tests. Record the exact command and exit code for each; keep
   the tail of any failure output.
4. **Exercise every acceptance criterion against the running software.** Use
   the interface the criterion describes — CLI, HTTP endpoint, UI, file
   output, API response. Prefer real interaction over mocks. Capture logs,
   screenshots, or state dumps when visual or persistent evidence matters.
   Headless or offscreen checks establish logic, not visual correctness.
5. **Check the negative cases.** Confirm spec-forbidden behaviour is absent,
   named error paths behave, and edge cases from the spec hold.
6. **Check adjacent behaviour** named in the spec for regressions.
7. **Verdict per criterion: PASS / FAIL / BLOCKED.** Attach the exact command
   or action, exit code or observed output, and artifact path where relevant.
   BLOCKED means an environment limitation, not a pass.
8. **Report** the overall verdict, the branch/commit under test, all evidence,
   and the routing recommendation for any FAIL.

## Loop-back routing

Do not patch code inside this stage. Route a failure back to the earliest
earlier skill whose output is wrong:

| Failure kind | Route back to | Then |
|---|---|---|
| Design or ADR assumption contradicts observed behaviour | `grill-with-docs` | to-spec → to-tickets → implement → verify |
| Acceptance criteria wrong, stale, missing, or ambiguous | `to-spec` | to-tickets → implement → verify |
| Valid behaviour with no ticket covering it | `to-tickets` | implement → verify |
| Code defect against a correct spec | `implement` | verify |

After the rework, re-run verification on the new commits. A full cycle
(earlier skill → implement → verify) counts as one iteration. After two
iterations without a clean verification, stop and report in the final summary
rather than looping forever. If the rework changed the diff, re-run
`code-review` after verification is clean.

## Pitfalls

- Treating a green build or a passing unit suite as proof the feature works.
  Observe the behaviour the spec describes.
- Reporting "tests passed" without command, exit code, and observed output.
- Trusting a capture that shows a blank window; confirm the target is visible.
- Editing code here instead of routing back to `implement`.
- Silently converting BLOCKED into PASS when the environment prevents a check.
- Skipping forbidden-behaviour checks; absence matters as much as presence.

## Verification

Done when every acceptance criterion is marked PASS with concrete evidence,
no blocking FAIL remains, BLOCKED items are reported with their limitation,
and the report names the branch and commit that were tested.
