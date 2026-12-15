variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from networking module"
  type        = string
}

variable "container_port" {
  description = "Application container port"
  type        = number
  default     = 8000
}
