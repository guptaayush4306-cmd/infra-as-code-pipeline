# ==========================================
# 1. ALB Security Group
# ==========================================

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-alb-sg"
  }
}


# ==========================================
# 2. ECS Security Group
# ==========================================

resource "aws_security_group" "ecs" {
  name        = "${var.name_prefix}-ecs-sg"
  description = "Security group for ECS Fargate tasks"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-ecs-sg"
  }
}


# ==========================================
# 3. Allow HTTP traffic to ALB
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  description = "Allow public HTTP traffic"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}


# ==========================================
# 4. Allow ALB outbound traffic to ECS
# ==========================================

resource "aws_vpc_security_group_egress_rule" "alb_to_ecs" {
  security_group_id = aws_security_group.alb.id

  referenced_security_group_id = aws_security_group.ecs.id

  description = "Allow ALB traffic to ECS"
  from_port   = var.container_port
  to_port     = var.container_port
  ip_protocol = "tcp"
}


# ==========================================
# 5. Allow ECS inbound traffic from ALB
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id = aws_security_group.ecs.id

  referenced_security_group_id = aws_security_group.alb.id

  description = "Allow application traffic from ALB"
  from_port   = var.container_port
  to_port     = var.container_port
  ip_protocol = "tcp"
}


# ==========================================
# 6. Allow ECS outbound HTTPS traffic
# ==========================================

resource "aws_vpc_security_group_egress_rule" "ecs_https" {
  security_group_id = aws_security_group.ecs.id

  description = "Allow HTTPS for ECR and AWS services"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}


# ==========================================
# 7. Get AWS Account and Region
# ==========================================

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}


# ==========================================
# 8. ECS IAM Trust Policy
# ==========================================

data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type = "Service"

      identifiers = [
        "ecs-tasks.amazonaws.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        data.aws_caller_identity.current.account_id
      ]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"

      values = [
        "arn:aws:ecs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:*"
      ]
    }
  }
}


# ==========================================
# 9. ECS Task Execution Role
# ==========================================

resource "aws_iam_role" "ecs_execution_role" {
  name = "${var.name_prefix}-ecs-execution-role"

  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

  tags = {
    Name = "${var.name_prefix}-ecs-execution-role"
  }
}


# ==========================================
# 10. Attach ECS Execution Policy
# ==========================================

resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role = aws_iam_role.ecs_execution_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


# ==========================================
# 11. ECS Application Task Role
# ==========================================

resource "aws_iam_role" "ecs_task_role" {
  name = "${var.name_prefix}-ecs-task-role"

  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

  tags = {
    Name = "${var.name_prefix}-ecs-task-role"
  }
}