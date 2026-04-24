#!/usr/bin/env bash
set -euo pipefail

# Close the open PR on GitHub for the given head branch using a token.
# Usage: export GITHUB_TOKEN='<token>'
#        ./scripts/close_pr.sh

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "ERROR: GITHUB_TOKEN env var not set. Set it to a GitHub Personal Access Token with repo scope." >&2
  exit 1
fi

OWNER=${REPO_OWNER:-ealexispvelasco-wq}
REPO=${REPO_NAME:-Proyecto-IA}
HEAD=${HEAD_BRANCH:-feature/agent-demo-pr}
BASE=${BASE_BRANCH:-main}

PRS=$(curl -s -H "Authorization: token $GITHUB_TOKEN" "https://api.github.com/repos/$OWNER/$REPO/pulls?head=${OWNER}:${HEAD}&state=open");
PR_NUMBER=$(echo "$PRS" | grep -m1 -o '"number": [0-9]*' | cut -d' ' -f2 | tr -d '"')

if [[ -z "$PR_NUMBER" ]]; then
  echo "No open PR found for head ${OWNER}:${HEAD}."
  exit 0
fi

echo "Closing PR #$PR_NUMBER from ${OWNER}:${HEAD} into ${BASE}"
curl -s -X PATCH -H "Authorization: token $GITHUB_TOKEN" -H "Content-Type: application/json" \
  -d '{"state":"closed"}' "https://api.github.com/repos/$OWNER/$REPO/pulls/$PR_NUMBER" >/dev/null
echo "PR closed."
