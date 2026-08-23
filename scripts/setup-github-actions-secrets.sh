#!/usr/bin/env bash
set -euo pipefail

REPO="${REPO:-ikechukwegbo/enterprise-infrastructure-platform}"
GITHUB_TOKEN="${GITHUB_TOKEN:-}"

if [ -z "$GITHUB_TOKEN" ]; then
  echo "Set GITHUB_TOKEN before running this script."
  exit 1
fi

for pair in \
  "DOCKER_USERNAME=your-dockerhub-username" \
  "DOCKER_PASSWORD=your-dockerhub-password" \
  "AWS_REGION=us-east-1" \
  "AWS_ROLE_TO_ASSUME=arn:aws:iam::<ACCOUNT_ID>:role/github-actions-oidc-role"; do
  NAME="${pair%%=*}"
  VALUE="${pair#*=}"
  curl -sS \
    -X PUT \
    -H "Accept: application/vnd.github+json" \
    -H "Authorization: Bearer ${GITHUB_TOKEN}" \
    https://api.github.com/repos/${REPO}/actions/secrets/${NAME} \
    -d "{\"encrypted_value\":\"\",\"key_id\":\"\",\"visibility\":\"all\",\"value\":\"${VALUE}\"}" >/dev/null
  echo "Set GitHub secret: ${NAME}"
done
