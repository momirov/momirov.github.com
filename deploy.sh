#!/usr/bin/env bash
# Builds the last commit, not the working tree, so uncommitted files never get published.
set -euo pipefail
cd "$(dirname "$0")"

msg="${1:-Rebuild site $(date -u '+%Y-%m-%d %H:%M UTC')}"
src=$(mktemp -d)
out=$(mktemp -d)
site=$(mktemp -d)
cleanup() {
  git worktree remove --force "$site" 2>/dev/null || true
  rm -rf "$src" "$out" "$site"
}
trap cleanup EXIT

git push origin source

git archive HEAD | tar -x -C "$src"
hugo --quiet -s "$src" -d "$out"

git fetch -q origin master
git worktree add -q --detach "$site" origin/master
rsync -a --delete --exclude=.git "$out/" "$site/"

git -C "$site" add -A
if git -C "$site" diff --cached --quiet; then
  echo "Site is already up to date."
  exit 0
fi
git -C "$site" commit -q -m "$msg"
git -C "$site" push -q origin HEAD:master
echo "Deployed $(git rev-parse --short HEAD) to master."
