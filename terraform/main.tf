locals {
  environment = terraform.workspace
  name_prefix = "${var.project_name}-${terraform.workspace}"
}