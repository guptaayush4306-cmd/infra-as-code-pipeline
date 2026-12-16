# ==========================================
# ECR Outputs
# ==========================================

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.ecr.repository_url
}

output "ecr_repository_name" {
  description = "ECR repository name"
  value       = module.ecr.repository_name
}

output "ecr_repository_arn" {
  description = "ECR repository ARN"
  value       = module.ecr.repository_arn
}

output "ecr_registry_id" {
  description = "ECR registry ID"
  value       = module.ecr.registry_id
}
# ==========================================
# ECS Outputs
# ==========================================

output "ecs_cluster_id" {
  value = module.compute.ecs_cluster_id
}

output "ecs_cluster_name" {
  value = module.compute.ecs_cluster_name
}

output "ecs_cluster_arn" {
  value = module.compute.ecs_cluster_arn
}

output "task_definition_arn" {
  value = module.compute.task_definition_arn
}

output "task_definition_family" {
  value = module.compute.task_definition_family
}

output "task_definition_revision" {
  value = module.compute.task_definition_revision
}
# ==========================================
# ALB Outputs
# ==========================================

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.compute.alb_dns_name
}

output "alb_arn" {
  description = "Application Load Balancer ARN"
  value       = module.compute.alb_arn
}

output "target_group_arn" {
  description = "Target Group ARN"
  value       = module.compute.target_group_arn
}

output "application_url" {
  description = "Public application URL"
  value       = "http://${module.compute.alb_dns_name}"
}
# ==========================================
# ECS Service Outputs
# ==========================================

output "ecs_service_name" {
  description = "ECS Service Name"
  value       = module.compute.ecs_service_name
}

output "ecs_service_id" {
  description = "ECS Service ID"
  value       = module.compute.ecs_service_id
}

output "desired_count" {
  description = "Desired ECS task count"
  value       = module.compute.desired_count
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = module.networking.nat_gateway_id
}
output "cloudwatch_log_group" {
  description = "CloudWatch Log Group Name"
  value       = module.monitoring.log_group_name
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch Log Group ARN"
  value       = module.monitoring.log_group_arn
}

output "autoscaling_min_capacity" {
  value = var.min_capacity
}

output "autoscaling_max_capacity" {
  value = var.max_capacity
}

output "autoscaling_cpu_target" {
  value = var.cpu_target
}
# ==========================================
# GitHub Actions OIDC Outputs
# ==========================================

output "github_actions_role_arn" {
  description = "GitHub Actions IAM Role ARN"

  value = module.security.github_actions_role_arn
}

output "github_actions_role_name" {
  description = "GitHub Actions IAM Role Name"

  value = module.security.github_actions_role_name
}