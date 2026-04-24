#!/usr/bin/env bash
set -euo pipefail

# Prepare final PR branch, push and attempt to create PR using GitHub CLI if available.
# Environment:
# - REPO_URL for git remote
# - GITHUB_TOKEN for GitHub auth (if using gh pr)
# - HEAD_BRANCH is the temporary head from previous work (default: feature/agent-demo-pr)
# - BASE_BRANCH default: main

REPO_URL=${REPO_URL:-https://github.com/ealexispvelasco-wq/Proyecto-IA.git}
HEAD_BRANCH=${HEAD_BRANCH:-feature/agent-demo-pr}
BASE_BRANCH=${BASE_BRANCH:-main}

BRANCH_FINAL="feature/agent-demo-pr-final-$(date +%Y%m%d%H%M%S)"

echo "Initializing local git repository (if not present) ..."
git init 2>/dev/null || true
git remote add origin "$REPO_URL" 2>/dev/null || true
git fetch origin 2>/dev/null || true

echo "Creating final branch $BRANCH_FINAL based on main ..."
git checkout -b "$BRANCH_FINAL" origin/main 2>/dev/null || git checkout -b "$BRANCH_FINAL"

echo "Adding all changes to the final branch..."
git add -A
if git diff --cached --quiet; then
  echo "No changes to commit on final branch."
else
  git commit -m "feat: final agent vacations platform patch set (demo)"
fi

echo "Pushing final branch to origin..."
git push -u origin "$BRANCH_FINAL" || true

echo "Attempting to create PR with GitHub CLI..."
if command -v gh >/dev/null 2>&1; then
  gh pr create --title "Presentación Plataforma Multi-Agente: Gestión de Vacaciones" --body-file PR_BODY.md --head "$BRANCH_FINAL" --base main --repo "$REPO_URL" || true
else
  echo "GitHub CLI not found. Skipping PR creation; please create PR manually or install gh CLI."
fi

echo "Done. Final branch: $BRANCH_FINAL"
