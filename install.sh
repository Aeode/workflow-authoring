#!/usr/bin/env bash
# Install the bundled Hermes Agent skills into the local skills tree.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
TARGET="$HERMES_HOME/skills"
DRY_RUN=0
FORCE=0

usage() {
  printf 'Usage: %s [--dry-run] [--force]\n' "$0"
  printf '  --dry-run  print the install plan without copying files\n'
  printf '  --force    overwrite existing skill directories\n'
  printf 'HERMES_HOME overrides the Hermes home directory (default: $HOME/.hermes)\n'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ ! -d "$REPO_DIR/skills" ]; then
  printf 'No skills/ directory next to %s\n' "$0" >&2
  exit 1
fi

printf 'Installing skills into %s\n' "$TARGET"
find "$REPO_DIR/skills" -mindepth 2 -maxdepth 2 -type d -print | sort | while IFS= read -r src; do
  category="$(basename "$(dirname "$src")")"
  name="$(basename "$src")"
  dest="$TARGET/$category/$name"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '  would copy %s/%s -> %s\n' "$category" "$name" "$dest"
  elif [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    printf '  skip      %s/%s (exists; use --force to overwrite)\n' "$category" "$name"
  else
    mkdir -p "$(dirname "$dest")"
    rm -rf "$dest"
    cp -R "$src" "$dest"
    printf '  installed %s/%s\n' "$category" "$name"
  fi
done

if [ "$DRY_RUN" -eq 1 ]; then
  printf '\nDry run complete. No files were changed.\n'
else
  printf '\nDone. Restart Hermes so the skill loader picks up new skills.\n'
fi
