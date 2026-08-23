# Enterprise Infrastructure Platform

This repository is a starter DavOps platform for automating infrastructure provisioning and application delivery using GitHub Actions, Terraform, Docker, and Kubernetes.

## Repository structure

- `.github/workflows/terraform-deploy.yml` - Terraform validation, plan, and deploy pipeline
- `.github/workflows/build-push-docker.yml` - Docker image build and registry push pipeline
- `.github/workflows/kubernetes-deploy.yml` - Kubernetes deployment workflow for dev, staging, and production
- `infra/terraform/` - Terraform modules and environment hierarchies
- `k8s/` - Kubernetes deployment manifests
- `app/` - Containerized application assets
- `.github/pull_request_template.md` - Standard pull request checklist

## Branch strategy

The recommended branch model is:

- `main` - production-ready code and live production deployment
- `develop` - integration branch for staging and pre-production validation
- `feature/*` - feature work and bug fixes
- `hotfix/*` - urgent production fixes

Pull requests should target `develop` for normal work and `main` only for release-hardened changes.

## Multi-environment AWS architecture

The Terraform layout separates environments so each stage can be managed independently:

- `infra/terraform/environments/dev` - development VPC and EKS cluster
- `infra/terraform/environments/staging` - staging VPC and EKS cluster
- `infra/terraform/environments/production` - production VPC and EKS cluster

Shared modules:

- `infra/terraform/modules/networking` - VPC, internet gateway, and public subnets
- `infra/terraform/modules/eks` - EKS cluster and managed node group

This gives a real layered infrastructure model used in enterprise environments.

## GitHub Actions flow

### Terraform Deploy

Runs on:

- pull requests to `main` and `develop`
- pushes to `main` and `develop`
- manual dispatch

It validates and plans infrastructure for each environment, and applies only on the approved production path.

### Build and Push Docker Image

Runs on app, Docker, or workflow changes and publishes the image to Docker Hub for the active release branch.

### Kubernetes Deploy

Deploys the application to the correct cluster:

- `develop` -> staging
- `main` -> production
- manual run -> chosen environment

## Required GitHub secrets

Set these repository secrets before enabling deployment:

- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`
- `AWS_REGION`
- `AWS_ROLE_TO_ASSUME`

Use GitHub OIDC instead of long-lived AWS access keys whenever possible. The repo is set to assume an AWS role using `id-token: write` and `aws-actions/configure-aws-credentials`.

## AWS OIDC for GitHub Actions

Use a GitHub OIDC role to avoid storing AWS static credentials in GitHub:

1. Create an IAM role trusted by the GitHub repository.
2. Add the repository and branch subject for `main` and `develop`.
3. Grant only the minimum required permissions for Terraform and EKS deployment.
4. Store the role ARN in `AWS_ROLE_TO_ASSUME`.

A helper script is provided in [scripts/create-oidc-role.sh](scripts/create-oidc-role.sh) to create the role with a trust policy for GitHub Actions.

## Kubernetes ingress and TLS

The Helm chart includes an ingress resource and optional certificate configuration for TLS termination. For production, pair this with:

- an ingress controller such as NGINX Ingress
- cert-manager with a ClusterIssuer
- a public DNS name pointing to the ingress load balancer

Example values:

- `ingress.enabled=true`
- `ingress.host=app.example.com`
- `ingress.tls.enabled=true`
- `ingress.tls.clusterIssuer=letsencrypt-prod`

## Helm deployment chart

A Helm chart is included in [helm/enterprise-infrastructure-platform](helm/enterprise-infrastructure-platform) and can be deployed with:

- `helm dependency update`
- `helm install enterprise-infrastructure-platform ./helm/enterprise-infrastructure-platform --namespace default --create-namespace`

The chart includes a deployment, service, ingress, and certificate template.

## Production-ready branch protection

Configure branch protection for both `develop` and `main` with:

- require pull request before merging
- require at least 1 approving review
- require status checks to pass before merging
- require conversation resolution
- require branches to be up to date before merging
- restrict direct pushes to matching branches
- enforce administrators to follow the same policy

Recommended required checks:

- `Terraform Deploy`
- `Build and Push Docker Image`
- `Kubernetes Deploy`

A helper script is included in `scripts/setup-branch-protection.sh` to automate this with the GitHub CLI.

## Recommended release flow

1. Create a feature branch from `develop`
2. Commit and push changes
3. Open a PR into `develop`
4. Validate Terraform, Docker, and Kubernetes checks
5. Merge after approval
6. Promote `develop` to `main` for production release

## Example deployment story

- feature branches merge into `develop`
- staging environment receives the validated build
- a release PR is opened to `main`
- production deployment is approved and released
- Kubernetes and Terraform apply the production deployment configuration
