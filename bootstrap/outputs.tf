output "s3_bucket_name" {
  description = "Terraform state bucket name"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "s3_bucket_arn" {
  description = "Terraform state bucket ARN"
  value       = aws_s3_bucket.terraform_state.arn
}

output "dynamodb_table_name" {
  description = "Terraform locking table name"
  value       = aws_dynamodb_table.terraform_locks.name
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}