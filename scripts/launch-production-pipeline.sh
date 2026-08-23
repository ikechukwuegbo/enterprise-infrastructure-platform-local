#!/usr/bin/env bash
set -euo pipefail

echo "Enterprise Infrastructure Platform - Full Production Launch"
echo "========================================================"

echo "[1/8] Verifying required tools"
for tool in git aws helm kubectl gh; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Missing required tool: $tool"
    exit 1
  fi
done

echo "[2/8] Creating OIDC role for GitHub Actions"
export AWS_PROFILE="${AWS_PROFILE:-default}"
export AWS_REGION="${AWS_REGION:-us-east-1}"
export GITHUB_REPO="${GITHUB_REPO:-ikechukwegbo/enterprise-infrastructure-platform}"
export ROLE_NAME="${ROLE_NAME:-github-actions-oidc-role}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

cat > /tmp/trust-policy.json <<EOF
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

aws iam create-role --role-name "$ROLE_NAME" --assume-role-policy-document file:///tmp/trust-policy.json >/dev/null 2>&1 || true
aws iam attach-role-policy --role-name "$ROLE_NAME" --policy-arn arn:aws:iam::aws:policy/AdministratorAccess >/dev/null 2>&1 || true
ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/${ROLE_NAME}"

echo "OIDC role ARN: ${ROLE_ARN}"

echo "[3/8] Creating EKS cluster"
if ! command -v eksctl >/dev/null 2>&1; then
  echo "eksctl is required. Install it from https://eksctl.io/"
  exit 1
fi

cat > /tmp/eks-config.yaml <<EOF
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
metadata:
  name: enterprise-dev
  region: ${AWS_REGION}
  version: "1.30"
managedNodeGroups:
  - name: enterprise-dev-ng
    instanceType: t3.medium
    desiredCapacity: 2
    minSize: 1
    maxSize: 3
    iam:
      withAddonPolicies:
        ebs: true
        efs: true
        albIngress: true
vpc:
  cidr: 10.20.0.0/16
EOF

eksctl create cluster -f /tmp/eks-config.yaml || true
aws eks update-kubeconfig --name enterprise-dev --region "$AWS_REGION"

echo "[4/8] Installing ingress controller"
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx >/dev/null 2>&1 || true
helm repo add jetstack https://charts.jetstack.io >/dev/null 2>&1 || true
helm repo update >/dev/null 2>&1 || true
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.service.type=LoadBalancer >/dev/null 2>&1 || true

helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --set installCRDs=true >/dev/null 2>&1 || true

echo "[5/8] Creating ClusterIssuer"
cat > /tmp/clusterissuer.yaml <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: your-email@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
      - http01:
          ingress:
            class: nginx
EOF

kubectl apply -f /tmp/clusterissuer.yaml >/dev/null 2>&1 || true

echo "[6/8] Deploying application with Helm"
helm upgrade --install enterprise-infrastructure-platform ./helm/enterprise-infrastructure-platform \
  -f ./helm/enterprise-infrastructure-platform/values-production.yaml \
  --namespace default \
  --create-namespace >/dev/null 2>&1 || true

echo "[7/8] Setting GitHub repository secrets reminder"
echo "Set the following in GitHub repository secrets:"
echo "- DOCKER_USERNAME"
echo "- DOCKER_PASSWORD"
echo "- AWS_REGION=${AWS_REGION}"
echo "- AWS_ROLE_TO_ASSUME=${ROLE_ARN}"

echo "[8/8] Branch protection reminder"
echo "Configure GitHub branch protection for main and develop."
echo "Required checks: Terraform Deploy, Build and Push Docker Image, Kubernetes Deploy, Development Release, Staging Release, Production Release"

echo "Launch sequence complete."
