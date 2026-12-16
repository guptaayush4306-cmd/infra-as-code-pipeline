variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention period"
  type        = number
  default     = 7
}