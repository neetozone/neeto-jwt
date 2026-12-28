#!/bin/bash
# Prints the version needed to release commit $1, or nothing if no PR labelled
# patch, minor or major was merged since the last release.
set -euo pipefail

LAST_TAG=$(git for-each-ref --count=1 --sort=-v:refname --format='%(refname:short)' 'refs/tags/v[0-9]*')
COMMITS=$(git rev-list "$LAST_TAG..$1")
LABELS=$(gh pr list --state merged --base main --limit 200 --json mergeCommit,labels |
  jq -r --arg commits "$COMMITS" '($commits | split("\n")) as $commits |
    .[] | select(.mergeCommit.oid as $oid | $commits | index($oid)) | .labels[].name')

IFS=. read -r MAJOR MINOR PATCH <<< "${LAST_TAG#v}"
if grep -qx major <<< "$LABELS"; then
  echo "$((MAJOR + 1)).0.0"
elif grep -qx minor <<< "$LABELS"; then
  echo "$MAJOR.$((MINOR + 1)).0"
elif grep -qx patch <<< "$LABELS"; then
  echo "$MAJOR.$MINOR.$((PATCH + 1))"
fi
