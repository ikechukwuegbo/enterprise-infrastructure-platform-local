#!/usr/bin/env bash
set -euo pipefail

REPO="${1:-$(git config --get remote.origin.url | sed -E 's#.*github.com[:/]([^/]+/[^/.]+)(\.git)?#\1#')}"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required. Install it first: https://cli.github.com/"
  exit 1
fi

for branch in main develop; do
  echo "Configuring branch protection for $branch"
  gh api \
    --method PUT \
    -H "Accept: application/vnd.github+json" \
    "/repos/${REPO}/branches/${branch}/protection" \
    -f required_status_checks[strict]=true \
    -f required_status_checks[checks][0][context]='Terraform Deploy' \
    -f required_status_checks[checks][1][context]='Build and Push Docker Image' \
    -f required_status_checks[checks][2][context]='Kubernetes Deploy' \
    -f enforce_admins=true \
    -f required_pull_request_reviews[required_approving_review_count]=1 \
    -f required_pull_request_reviews[dismiss_stale_reviews]=true \
    -f required_pull_request_reviews[require_code_owner_reviews]=false \
    -f required_pull_request_reviews[required_approving_review_count]=1 \
    -f restrictions=null \
    -f required_linear_history=false \
    -f allow_force_pushes=false \
    -f allow_deletions=false \
    -f block_creations=false \
    -f required_conversation_resolution=true

  echo "Branch protection updated for ${branch}"
done
