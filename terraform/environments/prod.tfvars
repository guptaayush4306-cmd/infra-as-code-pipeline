# Production Environment

aws_region   = "ap-south-1"
project_name = "cloudshop"

# Networking

vpc_cidr = "10.2.0.0/16"

availability_zones = [
  "ap-south-1a",
  "ap-south-1b"
]

enable_nat_gateway = true

# Application

image_tag      = "v1"
container_port = 8000

# ECS Configuration

task_cpu      = 512
task_memory   = 1024
desired_count = 2

# Monitoring

log_retention_days = 30

# Auto Scaling

min_capacity = 2
max_capacity = 6
cpu_target   = 60