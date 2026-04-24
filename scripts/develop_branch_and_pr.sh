#!/usr/bin/env bash
set -euo pipefail

# Create a develop branch from main, apply current working changes, push and open a PR.
# Uses PR_BODY.md as PR body if available.

BASE_BRANCH="${BASE_BRANCH:-main}"
DEVELOP_BRANCH="develop"
REPO_ORIGIN="${REPO_ORIGIN:-origin}"

echo "Fetching origin and updating local main..."
git fetch "$REPO_ORIGIN" --prune
git switch "$BASE_BRANCH" 2>/dev/null || true
git pull "$REPO_ORIGIN" "$BASE_BRANCH" || true

echo "Creating develop branch from ${BASE_BRANCH}..."
git checkout -B "$DEVELOP_BRANCH" "$BASE_BRANCH"

if ! git diff --quiet; then
  echo "Committing current changes to develop..."
  git add -A
  git commit -m "feat: apply final agent vacations patch set to develop branch"
fi

echo "Pushing develop branch to origin..."
git push -u "$REPO_ORIGIN" "$DEVELOP_BRANCH" || true

echo "Attempting to create PR from develop to ${BASE_BRANCH}..."
if command -v gh >/dev/null 2>&1; then
  gh pr create --title "Develop branch for agent vacations demo" --body-file PR_BODY.md --head "$DEVELOP_BRANCH" --base "$BASE_BRANCH" --repo "$REPO_ORIGIN/ealexispvelasco-wq/Proyecto-IA" --web || true
else
  echo "GitHub CLI not found. Create PR manually via GitHub UI or API."
fi

echo "Develop branch ready: ${DEVELOP_BRANCH}."
echo "If a PR was created, provide the URL to proceed with approval."
