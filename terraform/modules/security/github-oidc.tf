# ==========================================
# 1. GitHub Repository Configuration
# ==========================================

locals {
  github_repository = "guptaayush4306-cmd@234567329/infra-as-code-pipeline@1497372400"

  github_oidc_subjects = {
    cloudshop-dev = "repo:${local.github_repository}:ref:refs/heads/main"

    cloudshop-staging = "repo:${local.github_repository}:environment:staging"

    cloudshop-prod = "repo:${local.github_repository}:environment:production"
  }
}


# ==========================================
# 2. Existing GitHub OIDC Provider
# ==========================================

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}


# ==========================================
# 3. GitHub Actions IAM Trust Policy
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

    # Verify AWS STS audience

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }

    # Verify GitHub repository and environment

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        local.github_oidc_subjects[var.name_prefix]
      ]
    }
  }
}


# ==========================================
# 4. GitHub Actions IAM Role
# ==========================================

resource "aws_iam_role" "github_actions" {
  count = contains(keys(local.github_oidc_subjects), var.name_prefix) ? 1 : 0

  name = "${var.name_prefix}-github-actions-role"

  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json

  max_session_duration = 3600

  tags = {
    Name = "${var.name_prefix}-github-actions-role"
  }
}


# ==========================================
# 5. GitHub Actions Permission Policy
# ==========================================

data "aws_iam_policy_document" "github_permissions" {

  # ------------------------------------------
  # ECR Authentication
  # ------------------------------------------

  statement {
    sid    = "ECRAuthentication"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }


  # ------------------------------------------
  # ECR Image Push and Pull
  # ------------------------------------------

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


  # ------------------------------------------
  # Read ECS Task Definitions
  # ------------------------------------------

  statement {
    sid    = "DescribeECSTaskDefinition"
    effect = "Allow"

    actions = [
      "ecs:DescribeTaskDefinition"
    ]

    resources = ["*"]
  }


  # ------------------------------------------
  # Register ECS Task Definitions
  # ------------------------------------------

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


  # ------------------------------------------
  # ECS Service Deployment
  # ------------------------------------------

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


  # ------------------------------------------
  # Pass ECS IAM Roles
  # ------------------------------------------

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
# 6. Attach Inline IAM Policy
# ==========================================

resource "aws_iam_role_policy" "github_actions" {
  count = contains(keys(local.github_oidc_subjects), var.name_prefix) ? 1 : 0

  name = "${var.name_prefix}-github-actions-policy"

  role = aws_iam_role.github_actions[0].id

  policy = data.aws_iam_policy_document.github_permissions.json
}