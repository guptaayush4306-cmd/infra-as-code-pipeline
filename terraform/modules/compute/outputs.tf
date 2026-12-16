output "ecs_cluster_id" {
  description = "ECS Cluster ID"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_name" {
  description = "ECS Cluster Name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ECS Cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "task_definition_arn" {
  description = "ECS Task Definition ARN"
  value       = aws_ecs_task_definition.app.arn
}

output "task_definition_family" {
  description = "ECS Task Definition Family"
  value       = aws_ecs_task_definition.app.family
}

output "task_definition_revision" {
  description = "ECS Task Definition Revision"
  value       = aws_ecs_task_definition.app.revision
}
# ==========================================
# ALB Outputs
# ==========================================

output "alb_dns_name" {
  description = "Public DNS name of ALB"
  value       = aws_lb.app.dns_name
}

output "alb_arn" {
  description = "Application Load Balancer ARN"
  value       = aws_lb.app.arn
}

output "target_group_arn" {
  description = "Target Group ARN"
  value       = aws_lb_target_group.app.arn
}

output "listener_arn" {
  description = "HTTP Listener ARN"
  value       = aws_lb_listener.http.arn
}
# ==========================================
# ECS Service Outputs
# ==========================================

output "ecs_service_name" {
  description = "ECS Service Name"
  value       = aws_ecs_service.app.name
}

output "ecs_service_id" {
  description = "ECS Service ID"
  value       = aws_ecs_service.app.id
}

output "desired_count" {
  description = "Desired number of ECS tasks"
  value       = aws_ecs_service.app.desired_count
}