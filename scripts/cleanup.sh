#!/bin/bash
# ============================================================
# Cleanup script: Remove K8s resources, then destroy Terraform
# ============================================================
# IMPORTANT: Delete K8s LoadBalancer services BEFORE terraform destroy
# Otherwise, the ELB created by K8s will block VPC deletion.

set -e

echo "=========================================="
echo "  EKS Cleanup Script"
echo "=========================================="
echo ""
echo "⚠️  This will destroy ALL resources!"
echo "    Press Ctrl+C within 5 seconds to cancel..."
sleep 5

# Step 1: Delete Kubernetes resources (removes the LoadBalancer/ELB)
echo ""
echo "🗑️  Step 1: Deleting Kubernetes resources..."
kubectl delete namespace sample-app --ignore-not-found=true
echo "   Waiting 30s for LoadBalancer to be deprovisioned..."
sleep 30

# Step 2: Destroy Terraform infrastructure
echo ""
echo "🏗️  Step 2: Destroying Terraform infrastructure..."
cd terraform
terraform destroy -auto-approve
cd ..

echo ""
echo "✅ All resources destroyed!"
echo "   Monthly cost: $0.00"
