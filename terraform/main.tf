# ==========================================
# Local Values
# ==========================================

locals {
  environment = terraform.workspace
  name_prefix = "${var.project_name}-${terraform.workspace}"
}


# ==========================================
# Networking Module
# ==========================================

module "networking" {
  source = "./modules/networking"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  enable_nat_gateway = var.enable_nat_gateway
}


# ==========================================
# Security Module
# ==========================================

module "security" {
  source = "./modules/security"

  name_prefix    = local.name_prefix
  vpc_id         = module.networking.vpc_id
  container_port = var.container_port
}


# ==========================================
# ECR Module
# ==========================================

module "ecr" {
  source = "./modules/ecr"

  name_prefix          = local.name_prefix
  image_tag_mutability = "IMMUTABLE"
  scan_on_push         = true
}
# ==========================================
# Compute Module
# ==========================================

# ==========================================
# Compute Module
# ==========================================

module "compute" {
  source = "./modules/compute"

  name_prefix = local.name_prefix
  environment = local.environment


  # ECR Configuration

  ecr_repository_url = module.ecr.repository_url
  image_tag          = var.image_tag


  # Container Configuration

  container_port = var.container_port
  task_cpu       = var.task_cpu
  task_memory    = var.task_memory
  desired_count  = var.desired_count


  # IAM Configuration

  ecs_execution_role_arn = module.security.ecs_execution_role_arn
  ecs_task_role_arn      = module.security.ecs_task_role_arn


  # Networking Configuration

  vpc_id             = module.networking.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids


  # Security Groups

  alb_security_group_id = module.security.alb_security_group_id
  ecs_security_group_id = module.security.ecs_security_group_id


  # Wait for networking and IAM resources

  depends_on = [
    module.networking,
    module.security
  ]
}