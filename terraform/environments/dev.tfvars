# Networking

enable_nat_gateway = true

# Application

image_tag = "v1"

# ECS Configuration

task_cpu      = 256
task_memory   = 512
desired_count = 2

# Monitoring

log_retention_days = 7

# Auto Scaling

min_capacity = 2
max_capacity = 6
cpu_target   = 60