#!/usr/bin/env bash
# Put the website back to a known-good state, without losing history.
#
#   scripts/rollback.sh                       -> back to the newest backup/* branch
#   scripts/rollback.sh backup/known-good-2026-09-29
#
# It replaces every file with the copy from the backup branch and records that
# as a NEW commit on top of what is there, then pushes. Nothing is deleted from
# history and nothing is force-pushed, so the change you rolled back is still
# in the log if anyone needs to look at it later. The preview site rebuilds
# from the push within about a minute.
#
# Run it from a clone of the repository, on the branch you want to restore.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
git fetch origin --prune --quiet

point="${1:-}"
if [ -z "$point" ]; then
  point="$(git branch -r --list 'origin/backup/*' | sed 's#^ *origin/##' | sort | tail -n 1)"
fi
if [ -z "$point" ] || ! git rev-parse --verify --quiet "origin/$point" >/dev/null; then
  echo "No backup branch found. Backups are branches named backup/<label>." >&2
  exit 1
fi

current="$(git rev-parse --abbrev-ref HEAD)"
if [ -n "$(git status --porcelain)" ]; then
  echo "You have unsaved local changes on '$current'. Commit or discard them first." >&2
  exit 1
fi

echo "This will make '$current' match '$point' and push it."
echo "Everything changed since that backup will be undone on the live site."
read -r -p "Type yes to continue: " answer
[ "$answer" = "yes" ] || { echo "Nothing done."; exit 0; }

# Replace the working tree with the backup's files: anything the backup lacks
# is removed, anything it has is restored. This script keeps itself, so a
# roll-back to a backup taken before it existed does not delete it.
git rm -r --quiet --cached . >/dev/null
git clean -fdq -e scripts/rollback.sh
git checkout "origin/$point" -- .
git add -A

if git diff --cached --quiet; then
  echo "'$current' already matches '$point'. Nothing to do."
  exit 0
fi

git commit --quiet -m "Roll back to $point

Every file restored to the state recorded on that backup branch. The commits
being undone remain in the history above this one."
git push origin "$current"
echo "Done. '$current' now matches '$point'."
