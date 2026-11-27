---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Call the skill loader with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, call the skill loader with "verify" to prove the change works, then "code-review" to review the diff.

Commit on the feature branch prepared for the task, never directly on `main`. If no branch exists, create it (and its worktree, where worktrees are the repo convention) before dispatching the implementer; the orchestrator prepares the branch and the implementer commits to it.

Pre-dispatch branch setup is the orchestrator's job, done before any implementer is spawned: verify the intended worktree parent directory is gitignored (`git check-ignore -q -- .worktree/`), create the branch and worktree from `main` (`git worktree add -b <branch> .worktree/<slug> main`), confirm with `git worktree list`, then hand the absolute worktree path to the implementer with an explicit "never work in the main checkout" instruction. Why: an in-repo worktree pollutes `git status` unless ignored, and a child pointed at the root checkout will commit to `main`.

Always-on rules for the implement stage:

- Implementation-stage work is performed by subagents dispatched by the orchestrating agent; the orchestrating agent does not write implementation files itself during this stage.
- Give the implementer a self-contained brief: fetched ticket title and body, current seam map, adjacent tickets' scope boundaries, exact build/test commands, and commit rules. Children start with no conversation history, so anything not written into their context does not exist for them.
- Where the build runs in a container, install dependencies and compile only inside that container; never install a toolchain on the host. Verify the artifact actually landed on the host after a container build.

Pitfalls:

- A linter rule with a misspelled or unsupported option key is silently ignored, so a clean result is indistinguishable from a rule that never ran; verify the rule flags a known-bad sample before trusting it (clang-tidy `readability-identifier-naming` needs `ConstantCase`/`GlobalConstantCase`/`MacroCase`/`MacroPrefix`, not `<Check>IdentifierCase`).
- Before assuming an API exists in a pinned toolchain or SDK (for example, a graphics drawing function absent from a pinned SDL3), confirm it against the installed headers/compiler in the build container; patch and rebuild small rather than coding against an API that may be absent.
- Give a rate or tuning constant one owning module and import it everywhere else; duplicate declarations with comments promising they stay in sync drift silently and change behaviour without failing tests. Export it from the module that owns the logic and have the entry point use it.
- Toolchain components installed in an ephemeral container or CI runner disappear when it exits; install and use them in the same invocation, and rely on the bind mount or workspace to carry generated files back.
- For visual acceptance of a graphical artifact, capture with the platform-native screenshot tool and confirm the target window is actually visible before trusting the image. Always SIGTERM any GUI process started for visual acceptance.
- An image build alone does not compile the project: a green build step may only construct the image. Run the compile explicitly in the foreground, check its exit code, then confirm the host artifact exists and was refreshed before reporting success. A detached "up -d --build" style command returns when the container starts, not when compilation finishes.
