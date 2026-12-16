output "alb_security_group_id" {
  description = "Security group ID for ALB"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "Security group ID for ECS"
  value       = aws_security_group.ecs.id
}

output "ecs_execution_role_arn" {
  description = "ECS execution role ARN"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "ECS application task role ARN"
  value       = aws_iam_role.ecs_task_role.arn
}
# ==========================================
# GitHub Actions IAM Role
# ==========================================

output "github_actions_role_arn" {
  description = "GitHub Actions IAM Role ARN"

  value = try(
    aws_iam_role.github_actions[0].arn,
    null
  )
}

output "github_actions_role_name" {
  description = "GitHub Actions IAM Role Name"

  value = try(
    aws_iam_role.github_actions[0].name,
    null
  )
}