# ==========================================
# General Configuration
# ==========================================

variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}


# ==========================================
# ECR Configuration
# ==========================================

variable "ecr_repository_url" {
  description = "ECR repository URL"
  type        = string
}

variable "image_tag" {
  description = "Docker image version"
  type        = string
  default     = "v1"
}


# ==========================================
# Container Configuration
# ==========================================

variable "container_port" {
  description = "FastAPI container port"
  type        = number
  default     = 8000
}

variable "task_cpu" {
  description = "CPU units for ECS task"
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Memory in MiB for ECS task"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 2
}


# ==========================================
# IAM Configuration
# ==========================================

variable "ecs_execution_role_arn" {
  description = "ECS task execution role ARN"
  type        = string
}

variable "ecs_task_role_arn" {
  description = "ECS application task role ARN"
  type        = string
}


# ==========================================
# Networking Configuration
# ==========================================

variable "vpc_id" {
  description = "VPC ID from networking module"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for ECS tasks"
  type        = list(string)
}


# ==========================================
# Security Group Configuration
# ==========================================

variable "alb_security_group_id" {
  description = "Security group ID for ALB"
  type        = string
}

variable "ecs_security_group_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}


# ==========================================
# CloudWatch Configuration
# ==========================================

variable "log_group_name" {
  description = "CloudWatch Log Group Name"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}


# ==========================================
# Auto Scaling Configuration
# ==========================================

variable "min_capacity" {
  description = "Minimum number of ECS tasks"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of ECS tasks"
  type        = number
  default     = 6
}

variable "cpu_target" {
  description = "Target CPU utilization percentage"
  type        = number
  default     = 60
}