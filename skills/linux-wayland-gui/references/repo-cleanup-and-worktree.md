# Repo cleanup and in-repo worktree conventions

Applies to C++ GUI projects (Pong on Wayland/SDL3) and any repo using AGENTS.md-driven worktrees.

## Worktree lifecycle (in-repo `.worktree/`)

1. Before creating any worktree, commit `.worktree/` to `.gitignore` (trailing slash, directories only). Verify: `git check-ignore -q -- .worktree/`.
2. Create with an explicit branch and flattened directory name:
   ```bash
   git worktree add -b <branch> .worktree/$(tr '/' '-' <<< "<branch>") main
   ```
3. Verify before merge: `git worktree list`, `git status --short`, `git log` inside the worktree.
4. Merge into `main`, then teardown: `git worktree remove <path>` (one path only), `git branch -d <branch>`, `git worktree prune`.

## Keep the codebase clean

- Remove scratch files, unused stubs, commented-out blocks, debug artifacts, and obsolete TODOs as part of every change.
- Do not add "just in case" files or speculative abstractions.
- Delete scratch/research docs after incorporating into AGENTS.md or a skill's references/.
- `git status` should show only intended changes before finishing.

## Pitfalls

- `git add -A` commits an untracked `.worktree/` as a gitlink (160000 index entry) if not ignored — breaks clones.
- `git worktree remove` refuses dirty trees unless `--force`, and refuses locked trees unless `--force --force`.
- Branch deletion fails while a worktree checks it out.
- Stale host `build/pong` can survive a container rebuild — extract fresh binaries via `podman create` + `podman cp`, never test a leftover build.
