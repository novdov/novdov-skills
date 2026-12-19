#!/usr/bin/env bash
set -eu

UPDATE=false
DEPLOY=false
ADMIN=false

for arg in "$@"; do
  case "$arg" in
    --update) UPDATE=true ;;
    --deploy) DEPLOY=true ;;
    --admin) ADMIN=true ;;
    *) echo "Unknown flag: $arg" >&2; exit 1 ;;
  esac
done

REPO=$(git remote get-url origin | sed 's|.*github.com[:/]||' | sed 's|\.git$||')
BRANCH=$(git branch --show-current)
BASE_BRANCH=$(gh pr view "$BRANCH" --repo "$REPO" --json baseRefName --jq '.baseRefName')
PR_NUMBER=$(gh pr view "$BRANCH" --repo "$REPO" --json number --jq '.number')

echo "Repo: $REPO"
echo "Branch: $BRANCH -> $BASE_BRANCH (PR #$PR_NUMBER)"

if [[ "$UPDATE" == true ]]; then
  echo "Updating branch with $BASE_BRANCH"
  gh api "repos/$REPO/pulls/$PR_NUMBER/update-branch" -X PUT
fi

CHECKS_OUTPUT=$(gh pr checks "$PR_NUMBER" --repo "$REPO" 2>&1) || true
if echo "$CHECKS_OUTPUT" | grep -qi "no checks reported"; then
  echo "No CI checks, proceeding to merge"
else
  echo "Waiting for CI checks"
  gh pr checks "$PR_NUMBER" --repo "$REPO" --watch
fi

MERGE_ARGS=(--squash --delete-branch)
if [[ "$ADMIN" == true ]]; then
  MERGE_ARGS+=(--admin)
fi

echo "Merging PR"
gh pr merge "$PR_NUMBER" --repo "$REPO" "${MERGE_ARGS[@]}"

git switch "$BASE_BRANCH"
git pull origin "$BASE_BRANCH"
git branch -D "$BRANCH"

if [[ "$DEPLOY" == true ]]; then
  echo "Pushing $BASE_BRANCH to release"
  git push origin "$BASE_BRANCH:release"
fi

echo "Done"
