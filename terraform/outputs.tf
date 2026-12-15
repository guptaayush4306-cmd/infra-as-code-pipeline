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