#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-https://github.com/ikechukwegbo/enterprise-infrastructure-platform.git}"
BRANCH_NAME="${2:-main}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "This is not a git repository. Run: git init"
  exit 1
fi

git remote remove origin >/dev/null 2>&1 || true
git remote add origin "$REPO_URL"
git checkout -B "$BRANCH_NAME"
git add .
git commit -m "Initial enterprise infrastructure platform setup" || true
git push -u origin "$BRANCH_NAME"

echo "Repository pushed to $REPO_URL"
echo "Create develop and configure branch protection next."
