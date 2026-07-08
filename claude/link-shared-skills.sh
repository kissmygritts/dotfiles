#!/usr/bin/env bash
# Symlink every skill in .claude-shared/skills into each account's skills dir.
# Run after adding/removing a shared skill. Idempotent; never touches real dirs.
set -euo pipefail
shopt -s nullglob

cd "$(dirname "$0")"
shared="$PWD/.claude-shared/skills"

for account in .claude .claude-mg; do
  dest="$account/skills"
  mkdir -p "$dest"

  # link every shared skill
  for skill in "$shared"/*/; do
    name=$(basename "$skill")
    target="$dest/$name"
    if [[ -e "$target" && ! -L "$target" ]]; then
      echo "skip $target (real directory, account-specific)"
      continue
    fi
    ln -sfn "../../.claude-shared/skills/$name" "$target"
  done

  # prune symlinks whose shared skill was deleted
  for link in "$dest"/*; do
    if [[ -L "$link" && ! -e "$link" ]]; then
      echo "prune $link (dangling)"
      rm "$link"
    fi
  done

  echo "$dest: linked"
done
