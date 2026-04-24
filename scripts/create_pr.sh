#!/usr/bin/env bash
set -euo pipefail

# Create a PR on GitHub for the agent-demo branch
# Usage: export GITHUB_TOKEN=...; export REPO_OWNER=...; export REPO_NAME=...; export HEAD_BRANCH=...; export BASE_BRANCH=...;
#        ./scripts/create_pr.sh [PR_BODY.md - optional path to body file]

BODY_FILE=${1:-PR_BODY.md}

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "ERROR: GITHUB_TOKEN environment variable is not set" >&2
  exit 1
fi

OWNER="${REPO_OWNER:-ealexispvelasco-wq}"
REPO="${REPO_NAME:-Proyecto-IA}"
HEAD="${HEAD_BRANCH:-feature/agent-demo-pr}"
BASE="${BASE_BRANCH:-main}"
BODY=$(<"$BODY_FILE" | sed ':a;N;$!ba;s/"/\\"/g')

read -r -d '' PAYLOAD << EOF
{
  "title": "Presentación Plataforma Multi-Agente: Gestión de Vacaciones",
  "head": "$HEAD",
  "base": "$BASE",
  "body": "$BODY"
}
EOF

echo "Creating PR for $OWNER/$REPO (head=$HEAD, base=$BASE)"
RESPONSE=$(curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" -d "$PAYLOAD" "https://api.github.com/repos/$OWNER/$REPO/pulls")

URL=$(echo "$RESPONSE" | jq -r '.html_url')
if [[ "$URL" != "null" && -n "$URL" ]]; then
  echo "PR created: $URL"
else
  echo "Failed to create PR. Response: $RESPONSE" >&2
  exit 1
fi
