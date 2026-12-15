output "environment" {
  description = "Current Terraform workspace"
  value       = local.environment
}

output "name_prefix" {
  description = "Resource naming prefix"
  value       = local.name_prefix
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}