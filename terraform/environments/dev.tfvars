# ==========================================
# Development Environment
# ==========================================

aws_region   = "ap-south-1"
project_name = "cloudshop"


# ==========================================
# Networking Configuration
# ==========================================

vpc_cidr = "10.0.0.0/16"

availability_zones = [
  "ap-south-1a",
  "ap-south-1b"
]

enable_nat_gateway = true


# ==========================================
# Application Configuration
# ==========================================

image_tag      = "v1"
container_port = 8000


# ==========================================
# ECS Fargate Configuration
# ==========================================

task_cpu      = 256
task_memory   = 512
desired_count = 2


# ==========================================
# CloudWatch Monitoring Configuration
# ==========================================

log_retention_days = 7


# ==========================================
# Auto Scaling Configuration
# ==========================================

min_capacity = 2
max_capacity = 6
cpu_target   = 60