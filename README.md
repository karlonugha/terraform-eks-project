# Terraform EKS Project

A complete AWS EKS (Elastic Kubernetes Service) deployment using Terraform, demonstrating how Docker, Kubernetes, and Infrastructure-as-Code work together.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Cloud                             │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                    VPC (10.0.0.0/16)                   │  │
│  │                                                       │  │
│  │  ┌─────────────┐  ┌─────────────┐  (Public Subnets)  │  │
│  │  │  Subnet 1a  │  │  Subnet 1b  │  ← ALB lives here  │  │
│  │  └─────────────┘  └─────────────┘                     │  │
│  │                                                       │  │
│  │  ┌─────────────┐  ┌─────────────┐  (Private Subnets) │  │
│  │  │  Subnet 1a  │  │  Subnet 1b  │  ← Nodes live here │  │
│  │  └──────┬──────┘  └──────┬──────┘                     │  │
│  │         │                 │                            │  │
│  │  ┌──────▼─────────────────▼──────┐                    │  │
│  │  │       EKS Cluster             │                    │  │
│  │  │  ┌─────────────────────────┐  │                    │  │
│  │  │  │   Managed Node Group    │  │                    │  │
│  │  │  │  ┌─────┐  ┌─────┐      │  │                    │  │
│  │  │  │  │Node1│  │Node2│      │  │                    │  │
│  │  │  │  │(EC2)│  │(EC2)│      │  │                    │  │
│  │  │  │  └──┬──┘  └──┬──┘      │  │                    │  │
│  │  │  │     │         │         │  │                    │  │
│  │  │  │  ┌──▼──┐  ┌──▼──┐      │  │                    │  │
│  │  │  │  │Pods │  │Pods │      │  │                    │  │
│  │  │  │  └─────┘  └─────┘      │  │                    │  │
│  │  │  └─────────────────────────┘  │                    │  │
│  │  └───────────────────────────────┘                    │  │
│  │                                                       │  │
│  │  ┌─────────┐                                          │  │
│  │  │   ECR   │  ← Docker images stored here             │  │
│  │  └─────────┘                                          │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## What You'll Learn

| Layer | Tool | What It Does |
|-------|------|-------------|
| Infrastructure | Terraform | Creates VPC, EKS cluster, node groups, IAM roles |
| Orchestration | Kubernetes | Schedules pods, manages scaling, handles networking |
| Application | Docker | Packages the app into a portable container image |

## Project Structure

```
terraform-eks-project/
├── terraform/              # Infrastructure as Code
│   ├── main.tf            # Root module
│   ├── variables.tf       # Input variables
│   ├── outputs.tf         # Output values
│   ├── providers.tf       # Provider configuration
│   ├── terraform.tfvars.example
│   └── modules/
│       ├── vpc/           # VPC, subnets, NAT GW
│       ├── eks/           # EKS cluster + node group
│       └── ecr/           # Container registry
│
├── app/                   # Sample application
│   ├── Dockerfile         # Container build instructions
│   ├── package.json       # Node.js dependencies
│   ├── server.js          # Express API server
│   └── .dockerignore
│
├── k8s/                   # Kubernetes manifests
│   ├── namespace.yaml     # App namespace
│   ├── deployment.yaml    # Pod deployment (replicas, image, resources)
│   ├── service.yaml       # Internal service (ClusterIP)
│   ├── ingress.yaml       # External access (ALB Ingress)
│   └── hpa.yaml           # Horizontal Pod Autoscaler
│
├── scripts/               # Helper scripts
│   ├── deploy.sh          # Build, push, deploy workflow
│   └── cleanup.sh         # Tear everything down
│
└── docs/
    ├── CONCEPTS.md        # K8s concepts explained
    └── COST-ESTIMATE.md   # Monthly cost breakdown
```

## Application Endpoints

The sample Express app (`app/server.js`) exposes three endpoints:

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/` | Returns pod hostname, timestamp, app version, and node info — useful for verifying load balancing across pods |
| GET | `/health` | Returns `{ "status": "healthy" }` — used by Kubernetes liveness/readiness probes |
| GET | `/load` | Burns CPU for ~500ms — used to trigger HPA autoscaling during testing |

The server listens on the port defined by the `PORT` environment variable (default `3000`) and respects an optional `APP_VERSION` env var for version tagging.

## Prerequisites

- AWS CLI configured (`aws configure`)
- Terraform >= 1.5.0
- Docker installed
- kubectl installed

## Quick Start

```bash
# 1. Provision infrastructure
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply

# 2. Configure kubectl
aws eks update-kubeconfig --name eks-learning-dev --region us-east-1

# 3. Build and push Docker image
cd ../app
docker build -t sample-app .
# Tag and push to ECR (see deploy.sh for full commands)

# 4. Deploy to Kubernetes
cd ../k8s
kubectl apply -f namespace.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f hpa.yaml

# 5. Check status
kubectl get pods -n sample-app
kubectl get svc -n sample-app
```

## Estimated Monthly Cost

| Resource | Cost |
|----------|------|
| EKS Control Plane | $73/month |
| 2x t3.medium nodes | ~$60/month |
| NAT Gateway | ~$32/month |
| ECR Storage | ~$1/month |
| **Total** | **~$166/month** |

⚠️ **Destroy when not studying!** `cd terraform && terraform destroy`

## Key Concepts for SA Exam

- **EKS vs ECS**: EKS = managed Kubernetes (portable, complex). ECS = AWS-native (simpler, AWS-locked)
- **Fargate vs EC2 nodes**: Fargate = serverless (no nodes to manage). EC2 = you manage the instances
- **Node Groups**: Managed groups of EC2 instances that run your pods
- **kubectl**: CLI tool to interact with Kubernetes clusters
- **Pods**: Smallest deployable unit in K8s (one or more containers)
