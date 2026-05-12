# Cost Estimate

## Monthly Breakdown (us-east-1)

| Resource | Specification | Monthly Cost |
|----------|--------------|-------------|
| EKS Control Plane | Managed K8s API server | $73.00 |
| EC2 Nodes (2x t3.medium) | 2 vCPU, 4GB RAM each | ~$60.00 |
| NAT Gateway | Single NAT GW | ~$32.00 |
| ECR Storage | ~100MB images | ~$1.00 |
| CloudWatch Logs | Control plane logs | ~$2.00 |
| Data Transfer | Minimal | ~$1.00 |
| **Total** | | **~$169/month** |

## Cost Comparison: EKS vs ECS vs Fargate

| Setup | Monthly Cost | Complexity |
|-------|-------------|-----------|
| EKS + EC2 nodes (this project) | ~$169 | High |
| EKS + Fargate (no nodes) | ~$100-150 | Medium |
| ECS + EC2 | ~$95 | Medium |
| ECS + Fargate | ~$50-80 | Low |

## Tips to Reduce Cost

1. **Destroy when not studying**: `./scripts/cleanup.sh`
2. **Use 1 node instead of 2**: Set `node_desired_size = 1` (loses HA)
3. **Use t3.small**: Half the cost of t3.medium ($0.0208/hr vs $0.0416/hr)
4. **Use Spot Instances**: Add spot capacity to node group (60-90% savings, but nodes can be reclaimed)

## ⚠️ Important

EKS is expensive for learning. The control plane alone is $73/month with no way to reduce it.

**Recommendation**: Deploy → experiment for a few hours → destroy. Don't leave it running overnight.

```bash
# Deploy
cd terraform && terraform apply

# Study for a few hours...

# Destroy
./scripts/cleanup.sh
```
