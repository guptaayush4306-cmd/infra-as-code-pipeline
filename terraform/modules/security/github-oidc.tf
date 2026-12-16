# ==========================================
# 1. Existing GitHub OIDC Provider
# ==========================================

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}


# ==========================================
# 2. GitHub Actions Trust Policy
# ==========================================

data "aws_iam_policy_document" "github_assume_role" {

  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"

      identifiers = [
        data.aws_iam_openid_connect_provider.github.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        "repo:guptaayush4306-cmd@234567329/infra-as-code-pipeline@1497372400:ref:refs/heads/main"
      ]
    }
  }
}


# ==========================================
# 3. GitHub Actions IAM Role
# ==========================================

resource "aws_iam_role" "github_actions" {
  count = var.name_prefix == "cloudshop-dev" ? 1 : 0

  name = "${var.name_prefix}-github-actions-role"

  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json

  max_session_duration = 3600

  tags = {
    Name = "${var.name_prefix}-github-actions-role"
  }
}


# ==========================================
# 4. GitHub Actions Permission Policy
# ==========================================

data "aws_iam_policy_document" "github_permissions" {

  # ECR Authentication

  statement {
    sid    = "ECRAuthentication"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }


  # Push Docker Images to ECR

  statement {
    sid    = "ECRImagePush"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeImages",
      "ecr:ListImages"
    ]

    resources = [
      "arn:aws:ecr:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:repository/${var.name_prefix}-api"
    ]
  }


  # Read ECS Task Definitions

  statement {
    sid    = "DescribeECSTaskDefinition"
    effect = "Allow"

    actions = [
      "ecs:DescribeTaskDefinition"
    ]

    resources = ["*"]
  }


  # Register ECS Task Definitions

  statement {
    sid    = "RegisterECSTaskDefinition"
    effect = "Allow"

    actions = [
      "ecs:RegisterTaskDefinition"
    ]

    resources = [
      "arn:aws:ecs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:task-definition/${var.name_prefix}-task:*"
    ]
  }


  # ECS Service Deployment

  statement {
    sid    = "ECSDeployment"
    effect = "Allow"

    actions = [
      "ecs:UpdateService",
      "ecs:DescribeServices"
    ]

    resources = [
      "arn:aws:ecs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:service/${var.name_prefix}-cluster/${var.name_prefix}-service"
    ]
  }


  # Allow Passing Existing ECS IAM Roles

  statement {
    sid    = "PassECSRoles"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.ecs_execution_role.arn,
      aws_iam_role.ecs_task_role.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"

      values = [
        "ecs-tasks.amazonaws.com"
      ]
    }
  }
}


# ==========================================
# 5. Attach Inline IAM Policy
# ==========================================

resource "aws_iam_role_policy" "github_actions" {
  count = var.name_prefix == "cloudshop-dev" ? 1 : 0

  name = "${var.name_prefix}-github-actions-policy"

  role = aws_iam_role.github_actions[0].id

  policy = data.aws_iam_policy_document.github_permissions.json
}