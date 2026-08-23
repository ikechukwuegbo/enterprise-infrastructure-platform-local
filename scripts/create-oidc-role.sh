#!/usr/bin/env bash
set -euo pipefail

if ! command -v aws >/dev/null 2>&1; then
  echo "AWS CLI is required. Install it first and configure your profile."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required. Install it first."
  exit 1
fi

AWS_PROFILE="${AWS_PROFILE:-default}"
AWS_REGION="${AWS_REGION:-us-east-1}"
REPO="${1:-ikechukwegbo/enterprise-infrastructure-platform}"
ROLE_NAME="${2:-github-actions-oidc-role}"

cat > /tmp/github-oidc-trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text):oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": [
            "repo:${REPO}:ref:refs/heads/main",
            "repo:${REPO}:ref:refs/heads/develop"
          ]
        }
      }
    }
  ]
}
EOF

aws iam create-role \
  --profile "$AWS_PROFILE" \
  --region "$AWS_REGION" \
  --role-name "$ROLE_NAME" \
  --assume-role-policy-document file:///tmp/github-oidc-trust-policy.json

aws iam attach-role-policy \
  --profile "$AWS_PROFILE" \
  --region "$AWS_REGION" \
  --role-name "$ROLE_NAME" \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

echo "Created OIDC role: $ROLE_NAME"
echo "Set GitHub secret AWS_ROLE_TO_ASSUME to: arn:aws:iam::$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text):role/$ROLE_NAME"
