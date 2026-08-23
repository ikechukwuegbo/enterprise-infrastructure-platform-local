# Final GitHub setup checklist

## 1. Create the GitHub repository

- Create a new repository named `enterprise-infrastructure-platform`
- Set visibility to Public or Private according to your needs
- Do not initialize with a README if you are already pushing this project

## 2. Push the project

```bash
git init
bash scripts/push-to-github.sh https://github.com/ikechukwegbo/enterprise-infrastructure-platform.git main
```

## 3. Create the `develop` branch

```bash
git checkout -b develop
git push -u origin develop
```

## 4. Add repository secrets

Set these secrets in GitHub > Settings > Secrets and variables > Actions:

- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`
- `AWS_REGION`
- `AWS_ROLE_TO_ASSUME`

Example value for `AWS_ROLE_TO_ASSUME`:

```text
arn:aws:iam::<ACCOUNT_ID>:role/github-actions-oidc-role
```

## 5. Configure branch protection

For `main` and `develop`:

- Require a pull request before merging
- Require at least 1 approving review
- Require conversation resolution
- Require status checks to pass before merging
- Require branches to be up to date before merging
- Restrict direct pushes
- Enforce administrators

Required status checks:

- `Terraform Deploy`
- `Build and Push Docker Image`
- `Kubernetes Deploy`
- `Development Release`
- `Staging Release`
- `Production Release`

## 6. Confirm environment names in GitHub

Repository environments should exist for:

- `dev`
- `staging`
- `production`

Each environment can have separate protection rules if required.

## 7. Create AWS OIDC role

```bash
export AWS_PROFILE=default
export AWS_REGION=us-east-1
export GITHUB_REPO=ikechukwegbo/enterprise-infrastructure-platform
export ROLE_NAME=github-actions-oidc-role

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

cat > trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": [
            "repo:${GITHUB_REPO}:ref:refs/heads/main",
            "repo:${GITHUB_REPO}:ref:refs/heads/develop"
          ]
        }
      }
    }
  ]
}
EOF

aws iam create-role \
  --role-name ${ROLE_NAME} \
  --assume-role-policy-document file://trust-policy.json

aws iam attach-role-policy \
  --role-name ${ROLE_NAME} \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

## 8. Create the EKS cluster

```bash
bash scripts/create-eks-cluster.sh
aws eks update-kubeconfig --name enterprise-dev --region us-east-1
```

## 9. Install ingress and TLS

```bash
bash scripts/install-ingress-tls.sh
```

## 10. Deploy the app with Helm

```bash
helm upgrade --install enterprise-infrastructure-platform ./helm/enterprise-infrastructure-platform \
  -f ./helm/enterprise-infrastructure-platform/values-production.yaml \
  --namespace default \
  --create-namespace
```

## 11. Release flow

- Feature branch → pull request into `develop`
- Validate Terraform, Docker, and Kubernetes checks
- Merge to `develop`
- Run staging release workflow
- Merge into `main`
- Run production release workflow

## 12. Final validation

Check the following before production:

- `main` and `develop` are protected
- GitHub Actions all pass
- EKS cluster is healthy
- ingress controller is running
- cert-manager is active
- app is reachable via the configured DNS name
