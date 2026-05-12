#!/bin/bash
# ============================================================
# Deploy script: Build Docker image, push to ECR, deploy to EKS
# ============================================================
# Usage: ./scripts/deploy.sh [version]
# Example: ./scripts/deploy.sh v1.0.1

set -e

VERSION=${1:-"latest"}
REGION=$(cd terraform && terraform output -raw 2>/dev/null | grep -o 'us-[a-z]*-[0-9]' | head -1 || echo "us-east-1")
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REPO_NAME="eks-learning-dev-app"
ECR_URL="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
IMAGE_URI="${ECR_URL}/${REPO_NAME}:${VERSION}"

echo "=========================================="
echo "  EKS Deployment Script"
echo "=========================================="
echo "  Region:    ${REGION}"
echo "  Account:   ${ACCOUNT_ID}"
echo "  Image:     ${IMAGE_URI}"
echo "  Version:   ${VERSION}"
echo "=========================================="

# Step 1: Authenticate Docker with ECR
echo ""
echo "📦 Step 1: Authenticating with ECR..."
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_URL}

# Step 2: Build Docker image
echo ""
echo "🔨 Step 2: Building Docker image..."
cd app
docker build -t ${REPO_NAME}:${VERSION} .
cd ..

# Step 3: Tag and push to ECR
echo ""
echo "🚀 Step 3: Pushing to ECR..."
docker tag ${REPO_NAME}:${VERSION} ${IMAGE_URI}
docker push ${IMAGE_URI}

# Also tag as latest
if [ "${VERSION}" != "latest" ]; then
  docker tag ${REPO_NAME}:${VERSION} ${ECR_URL}/${REPO_NAME}:latest
  docker push ${ECR_URL}/${REPO_NAME}:latest
fi

# Step 4: Update Kubernetes deployment
echo ""
echo "☸️  Step 4: Deploying to Kubernetes..."

# Update the image in the deployment manifest
sed -i "s|image:.*|image: ${IMAGE_URI}|" k8s/deployment.yaml

# Apply manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml

# Step 5: Wait for rollout
echo ""
echo "⏳ Step 5: Waiting for rollout to complete..."
kubectl rollout status deployment/sample-app -n sample-app --timeout=120s

# Step 6: Show status
echo ""
echo "✅ Deployment complete!"
echo ""
echo "Pods:"
kubectl get pods -n sample-app
echo ""
echo "Service:"
kubectl get svc -n sample-app
echo ""
echo "To get the external URL:"
echo "  kubectl get svc sample-app -n sample-app -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
