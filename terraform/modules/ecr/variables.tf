variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "image_tag_mutability" {
  description = "Controls whether image tags can be overwritten"
  type        = string
  default     = "IMMUTABLE"
}

variable "scan_on_push" {
  description = "Enable image scanning on push"
  type        = bool
  default     = true
}