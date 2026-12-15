# ==========================================
# AWS Region
# ==========================================

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}


# ==========================================
# Project Name
# ==========================================

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "cloudshop"
}


# ==========================================
# VPC Configuration
# ==========================================

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}


# ==========================================
# Availability Zones
# ==========================================

variable "availability_zones" {
  description = "Availability zones for networking"
  type        = list(string)

  default = [
    "ap-south-1a",
    "ap-south-1b"
  ]
}


# ==========================================
# NAT Gateway Configuration
# ==========================================

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = false
}


# ==========================================
# Application Container Port
# ==========================================

variable "container_port" {
  description = "FastAPI application container port"
  type        = number
  default     = 8000
}
# ==========================================
# ECS Configuration
# ==========================================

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