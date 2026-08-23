#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
CLUSTER_NAME="${CLUSTER_NAME:-enterprise-dev}"
NODEGROUP_NAME="${NODEGROUP_NAME:-${CLUSTER_NAME}-ng}"
INSTANCE_TYPE="${INSTANCE_TYPE:-t3.medium}"
DESIRED_SIZE="${DESIRED_SIZE:-2}"
MIN_SIZE="${MIN_SIZE:-1}"
MAX_SIZE="${MAX_SIZE:-3}"
VPC_CIDR="${VPC_CIDR:-10.20.0.0/16}"

if ! command -v aws >/dev/null 2>&1; then
  echo "AWS CLI is required. Install it and configure your AWS profile first."
  exit 1
fi

if ! command -v eksctl >/dev/null 2>&1; then
  echo "eksctl is required. Install it from https://eksctl.io/"
  exit 1
fi

cat > /tmp/eks-config.yaml <<EOF
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
metadata:
  name: ${CLUSTER_NAME}
  region: ${AWS_REGION}
  version: "1.30"
managedNodeGroups:
  - name: ${NODEGROUP_NAME}
    instanceType: ${INSTANCE_TYPE}
    desiredCapacity: ${DESIRED_SIZE}
    minSize: ${MIN_SIZE}
    maxSize: ${MAX_SIZE}
    iam:
      withAddonPolicies:
        ebs: true
        efs: true
        albIngress: true
vpc:
  cidr: ${VPC_CIDR}
EOF

eksctl create cluster -f /tmp/eks-config.yaml

echo "Cluster ${CLUSTER_NAME} created successfully."
echo "Run: aws eks update-kubeconfig --name ${CLUSTER_NAME} --region ${AWS_REGION}"
