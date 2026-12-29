#!/bin/bash
# Prints the version needed to release commit $1, or nothing if no PR labelled
# patch, minor or major was merged since the last release.
set -euo pipefail

LAST_TAG=$(git for-each-ref --count=1 --sort=-v:refname --format='%(refname:short)' 'refs/tags/v[0-9]*')
COMMITS=$(git rev-list "$LAST_TAG..$1")
LABELS=""
for SHA in $COMMITS; do
  LABELS+=$(gh api "repos/$GITHUB_REPOSITORY/commits/$SHA/pulls" --jq ".[] |
    select(.merge_commit_sha == \"$SHA\") |
    select(.head.ref != \"bump-version\" or .user.login != \"github-actions[bot]\") | .labels[].name")$'\n'
done

IFS=. read -r MAJOR MINOR PATCH <<< "${LAST_TAG#v}"
if grep -qx major <<< "$LABELS"; then
  echo "$((MAJOR + 1)).0.0"
elif grep -qx minor <<< "$LABELS"; then
  echo "$MAJOR.$((MINOR + 1)).0"
elif grep -qx patch <<< "$LABELS"; then
  echo "$MAJOR.$MINOR.$((PATCH + 1))"
fi
