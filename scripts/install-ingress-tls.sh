#!/usr/bin/env bash
set -euo pipefail

EMAIL="${EMAIL:-your-email@example.com}"
CLUSTER_ISSUER_NAME="${CLUSTER_ISSUER_NAME:-letsencrypt-prod}"
HELM="${HELM:-helm}"

if ! command -v helm >/dev/null 2>&1; then
  echo "Helm is required. Install it first."
  exit 1
fi

helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo add jetstack https://charts.jetstack.io
helm repo update

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.service.type=LoadBalancer

helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --set installCRDs=true

cat > /tmp/clusterissuer.yaml <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: ${CLUSTER_ISSUER_NAME}
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: ${EMAIL}
    privateKeySecretRef:
      name: ${CLUSTER_ISSUER_NAME}
    solvers:
      - http01:
          ingress:
            class: nginx
EOF

kubectl apply -f /tmp/clusterissuer.yaml

echo "Ingress and cert-manager are installed."
echo "Set ingress values in the Helm chart to use clusterIssuer: ${CLUSTER_ISSUER_NAME}"
