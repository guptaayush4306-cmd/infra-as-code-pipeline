variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "cloudshop"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones for networking"
  type        = list(string)

  default = [
    "ap-south-1a",
    "ap-south-1b"
  ]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway"
  type        = bool
  default     = false
}

variable "container_port" {
  description = "FastAPI application container port"
  type        = number
  default     = 8000
}

variable "image_tag" {
  description = "Docker image version"
  type        = string
  default     = "v1"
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
  description = "Number of ECS tasks to maintain"
  type        = number
  default     = 2
}
# ==========================================
# Monitoring Configuration
# ==========================================

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}


# ==========================================
# Auto Scaling Configuration
# ==========================================

variable "min_capacity" {
  description = "Minimum ECS tasks"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum ECS tasks"
  type        = number
  default     = 6
}

variable "cpu_target" {
  description = "Target CPU utilization"
  type        = number
  default     = 60
}