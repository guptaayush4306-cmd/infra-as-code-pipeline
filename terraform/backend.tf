terraform {
  backend "s3" {
    bucket               = "cloudshop-tfstate-910965283858-ap-south-1"
    key                  = "cloudshop/terraform.tfstate"
    region               = "ap-south-1"
    dynamodb_table       = "cloudshop-terraform-locks"
    encrypt              = true
    workspace_key_prefix = "environments"
  }
}