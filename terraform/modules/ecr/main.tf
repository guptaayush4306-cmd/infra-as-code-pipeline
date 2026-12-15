# ==========================================
# 1. Create ECR Repository
# ==========================================

resource "aws_ecr_repository" "app" {
  name = "${var.name_prefix}-api"

  image_tag_mutability = var.image_tag_mutability

  force_delete = false

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.name_prefix}-api"
  }
}


# ==========================================
# 2. ECR Lifecycle Policy
# ==========================================

resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Remove untagged images older than 7 days"

        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 7
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}