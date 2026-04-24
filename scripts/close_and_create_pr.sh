#!/usr/bin/env bash
set -euo pipefail

# Close the current agent-demo PR and create a final PR with the complete changes.
# Assumes environment variables: GITHUB_TOKEN, REPO_OWNER, REPO_NAME, HEAD_BRANCH, BASE_BRANCH

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "ERROR: GITHUB_TOKEN env var must be set" >&2
  exit 1
fi
OWNER="${REPO_OWNER:-ealexispvelasco-wq}"
REPO="${REPO_NAME:-Proyecto-IA}"
HEAD_BR="${HEAD_BRANCH:-feature/agent-demo-pr}"
BASE_BR="${BASE_BRANCH:-main}"

echo "Closing existing PR (head=${HEAD_BR}) if any..."
bash scripts/close_pr.sh || true

echo "Preparing final PR branch..."
git fetch origin
git switch main
git pull --ff-only origin main
FINAL_BRANCH="feature/agent-demo-pr-final-$(date +%s)"
git checkout -b "$FINAL_BRANCH"

# Try to merge existing changes if the old head exists remotely
if git ls-remote --heads origin "$HEAD_BR" | grep -q "$HEAD_BR"; then
  echo "Merging origin/$HEAD_BR into $FINAL_BRANCH"
  git merge --no-ff --no-commit origin/$HEAD_BR || true
  git commit -m "Merge existing agent-demo patch set into final branch" || true
else
  echo "No remote branch origin/$HEAD_BR found; proceeding with current workspace changes"
fi

echo "Pushing final branch..."
git push -u origin "$FINAL_BRANCH"

echo "Creating PR from $FINAL_BRANCH to $BASE_BR..."
export HEAD_BRANCH="$FINAL_BRANCH"
bash scripts/create_pr.sh PR_BODY.md

echo "Done. Please check the PR URL printed by the previous command."
