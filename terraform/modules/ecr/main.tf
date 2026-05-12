locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# ============================================================
# ECR Repository
# ============================================================
# This is where your Docker images are stored.
# Think of it as a private Docker Hub for your AWS account.
# EKS nodes pull images from here when deploying pods.

resource "aws_ecr_repository" "app" {
  name                 = "${local.name_prefix}-app"
  image_tag_mutability = "MUTABLE"  # Allows overwriting tags (e.g., "latest")

  image_scanning_configuration {
    scan_on_push = true  # Automatically scan for vulnerabilities
  }

  tags = {
    Name = "${local.name_prefix}-app"
  }
}

# Lifecycle policy: keep only last 10 untagged images to save storage costs
resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only last 10 untagged images"
        selection = {
          tagStatus   = "untagged"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Keep only last 20 tagged images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 20
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
