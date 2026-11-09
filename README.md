# DevOps Platform Infrastructure

End-to-end DevOps platform deploying microservices on AWS EKS using Terraform, Helm, ArgoCD, GitHub Actions, Prometheus and Grafana.

## Project Overview

- **Infrastructure:** AWS (VPC, EKS, RDS PostgreSQL, ElastiCache Redis, ECR, Secrets Manager)
- **IaC:** Terraform (modular structure)
- **CI/CD:** GitHub Actions with OIDC authentication
- **GitOps:** ArgoCD (automated sync on code push)
- **Monitoring:** Prometheus + Grafana (kube-prometheus-stack)
- **Config Management:** Ansible
- **Service:** Retail store with 4 microservices (catalog, cart, orders, checkout)

## Directory Structure
├── .github/workflows/ # GitHub Actions CI pipelines
├── ansible/playbooks/ # Ansible playbooks
├── argocd/ # ArgoCD Application manifests
├── helm/ # Helm charts for microservices
├── kubernetes/ # Kubernetes manifests
├── monitoring/ # Prometheus & Grafana configs
├── scripts/ # Python automation scripts (boto3)
├── src/ # Microservice source code
│ ├── cart/
│ ├── catalog/
│ ├── orders/
│ └── checkout/
└── terraform/
├── vpc/ # VPC, subnets, IGW, route tables
├── eks/ # EKS cluster, node groups, IAM roles
├── eks-addons/ # ArgoCD, LB Controller, EBS CSI, Secrets CSI, Prometheus, Grafana
└── dataplane/ # RDS, ElastiCache, namespaces



## Prerequisites

- AWS CLI configured (`aws configure`)
- Terraform >= 1.5
- kubectl
- Helm 3
- S3 bucket for Terraform state (update `c3_remote_state.tf` in each module)

## Setup Instructions

### 1. Deploy Networking
```bash
cd terraform/vpc
terraform init
terraform apply
```

### 2. Deploy EKS Cluster
```bash
cd terraform/eks
terraform init
terraform apply
```

### 3. Configure kubectl
```bash
aws eks update-kubeconfig --region ap-south-1 --name devops-dev-eks
```

### 4. Deploy Cluster Add-ons
```bash
cd terraform/eks-addons
terraform init
terraform apply
```
Deploys: ArgoCD, AWS Load Balancer Controller, EBS CSI Driver, Secrets Store CSI Driver, Prometheus, Grafana.

### 5. Deploy Dataplane
```bash
cd terraform/dataplane
terraform init
terraform apply
```
Deploys: RDS PostgreSQL, ElastiCache Redis, app namespaces.

### 6. Deploy ArgoCD Applications
```bash
kubectl apply -f argocd/
```
ArgoCD automatically syncs and deploys all microservices from this repo.

### 7. Access Services
```bash
# ArgoCD URL
kubectl get svc argocd-server -n argocd

# Grafana URL
kubectl get svc -n monitoring

# App URL
kubectl get svc -n retail-store
```
Default Grafana login: `admin / admin`

## CI/CD Flow

1. Developer pushes code to `main`
2. GitHub Actions builds Docker image → pushes to ECR
3. ArgoCD detects change → deploys updated pod to EKS automatically
4. Prometheus scrapes metrics → Grafana shows cluster health

## Python Automation Scripts

Located in `scripts/` folder.

```bash
pip install boto3
```

| Script | Purpose |
|---|---|
| `ecr_cleanup.py` | Deletes old ECR images, keeps latest 5 |
| `pod_health_check.py` | Checks pod status, alerts on CrashLoopBackOff |
| `secret_rotation.py` | Rotates Secrets Manager credentials |

## Tech Stack

| Category | Tool |
|---|---|
| Cloud | AWS |
| IaC | Terraform |
| Container Orchestration | Kubernetes (EKS) |
| CI/CD | GitHub Actions |
| GitOps | ArgoCD |
| Monitoring | Prometheus, Grafana |
| Config Management | Ansible |
| Scripting | Python (boto3) |
| Containers | Docker, Helm |
