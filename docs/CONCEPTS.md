# Kubernetes Concepts for AWS Solutions Architect

## Core K8s Objects (What You Deploy)

### Pod
- Smallest deployable unit in Kubernetes
- Contains one or more containers that share networking and storage
- Ephemeral — they can be killed and recreated at any time
- You rarely create pods directly; use Deployments instead

### Deployment
- Declares the desired state: "I want 3 replicas of this container"
- Kubernetes ensures that state is maintained (self-healing)
- Handles rolling updates and rollbacks
- This is what you use 95% of the time

### Service
- Stable network endpoint for a set of pods
- Pods get random IPs that change; Services provide a fixed DNS name
- Types:
  - **ClusterIP**: Internal only (default)
  - **NodePort**: Exposes on each node's IP
  - **LoadBalancer**: Creates an AWS ELB/NLB

### Namespace
- Virtual cluster within a cluster
- Isolates resources (dev vs prod, team-a vs team-b)
- Resource quotas can be applied per namespace

### HPA (Horizontal Pod Autoscaler)
- Automatically scales pods based on CPU/memory/custom metrics
- Application-level scaling (more pods, not more nodes)

---

## EKS-Specific Concepts (AWS Exam Focus)

### Control Plane vs Data Plane

| | Control Plane | Data Plane |
|--|--------------|------------|
| What | API server, etcd, scheduler | Worker nodes running pods |
| Managed by | AWS (in EKS) | You (or Fargate) |
| Cost | $0.10/hr (~$73/month) | EC2 instance costs |
| HA | Multi-AZ by default | You configure node groups across AZs |

### Node Groups

- **Managed Node Groups**: AWS handles provisioning, AMI updates, draining
- **Self-Managed Nodes**: You manage EC2 instances yourself (more control, more work)
- **Fargate Profiles**: Serverless — no nodes at all, AWS runs each pod in isolation

### Networking (VPC Integration)

- EKS uses the **VPC CNI plugin** — each pod gets a real VPC IP address
- This means pods can communicate directly with other AWS services (RDS, ElastiCache)
- Subnets need specific tags for EKS to discover them:
  - Public: `kubernetes.io/role/elb = 1`
  - Private: `kubernetes.io/role/internal-elb = 1`

### IAM Integration

- **Cluster Role**: Permissions for the EKS service itself
- **Node Role**: Permissions for EC2 instances (pull ECR images, etc.)
- **IRSA (IAM Roles for Service Accounts)**: Fine-grained pod-level IAM (best practice)
  - Instead of giving all pods the node's permissions, each pod gets its own IAM role

### Storage

- **EBS CSI Driver**: Attach EBS volumes to pods (ReadWriteOnce)
- **EFS CSI Driver**: Shared file system across pods (ReadWriteMany)
- **PersistentVolumeClaim (PVC)**: How pods request storage

---

## Exam Scenarios

| Scenario | Answer |
|----------|--------|
| "Need to run containers with minimal management" | ECS with Fargate |
| "Need Kubernetes compatibility across clouds" | EKS |
| "Need serverless Kubernetes" | EKS with Fargate |
| "Need to scale pods based on traffic" | HPA |
| "Need to scale nodes based on pending pods" | Cluster Autoscaler or Karpenter |
| "Need pods to access RDS securely" | IRSA + Security Groups for Pods |
| "Need shared storage across pods" | EFS with EFS CSI Driver |
| "Need to run batch jobs on K8s" | Kubernetes Jobs/CronJobs on EKS |
| "Need service mesh for microservices" | AWS App Mesh or Istio on EKS |
| "Need to expose K8s service externally" | Service type LoadBalancer or AWS LB Controller + Ingress |

---

## Docker → ECR → EKS Flow

```
Developer writes code
    │
    ▼
Dockerfile packages it into an image
    │
    ▼
docker build → creates local image
    │
    ▼
docker push → pushes to ECR (AWS container registry)
    │
    ▼
Kubernetes Deployment references the ECR image
    │
    ▼
EKS pulls image from ECR → runs it as pods on nodes
    │
    ▼
Service exposes pods → users access the app
```

---

## Key kubectl Commands

```bash
# Cluster info
kubectl cluster-info
kubectl get nodes

# Deployments
kubectl get deployments -n sample-app
kubectl describe deployment sample-app -n sample-app
kubectl rollout status deployment/sample-app -n sample-app
kubectl rollout undo deployment/sample-app -n sample-app  # Rollback!

# Pods
kubectl get pods -n sample-app
kubectl logs <pod-name> -n sample-app
kubectl exec -it <pod-name> -n sample-app -- /bin/sh  # Shell into pod

# Services
kubectl get svc -n sample-app
kubectl describe svc sample-app -n sample-app

# Scaling
kubectl scale deployment sample-app --replicas=5 -n sample-app
kubectl get hpa -n sample-app --watch

# Debugging
kubectl get events -n sample-app --sort-by='.lastTimestamp'
kubectl top pods -n sample-app  # CPU/memory usage
```
