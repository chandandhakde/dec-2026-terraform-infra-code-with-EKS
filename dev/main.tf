locals {
  name = "${var.project_name}_${var.env_name}"
}

# ============================================================
# 1. DEVOPS VPC 
# ============================================================
# module "devops_vpc" {
#   source = "../modules/vpc"

#   vpc_name = var.devops_vpc_name
#   vpc_cidr = var.devops_vpc_cidr

#   public_subnets = {
#     devops_public = var.devops_public_subnet
#   }

#   private_subnets = {
#     devops_private = var.devops_private_subnet
#   }

#   database_prv_subnets = {}

# }


# ============================================================
# 2. APPLICATION VPC
# ============================================================
module "app_vpc" {
  source = "../modules/vpc"

  vpc_name = var.app_vpc_name
  vpc_cidr = var.app_vpc_cidr

  public_subnets = var.app_public_subnets

  private_subnets = var.app_private_subnets

  database_prv_subnets = var.app_db_subnets

}

# ============================================================
# 3. VPC PEERING
# ============================================================

# module "vpc_peering" {
#   source = "../modules/vpc_peering"

#   peering_name = "${local.name}_vpc_peering"

#   # Get DevOps VPC ID from VPC module
#   requester_vpc_id = module.devops_vpc.vpc_id

#   # Get all DevOps route tables
#   requester_route_table_ids = merge(
#     module.devops_vpc.private_route_table_ids,
#     {
#       public = module.devops_vpc.public_route_table_id
#     }
#   )

#   # DevOps VPC CIDR
#   requester_vpc_cidr = module.devops_vpc.vpc_cidr

#   # Get App VPC ID from VPC module
#   accepter_vpc_id = module.app_vpc.vpc_id

#   # Get all App route tables
#   accepter_route_table_ids = merge(
#     module.app_vpc.private_route_table_ids,
#     {
#       public = module.app_vpc.public_route_table_id
#     }
#   )
#   # App VPC CIDR
#   accepter_vpc_cidr = module.app_vpc.vpc_cidr
# }

# ============================================================
# 4. SECURITY GROUPS
# ============================================================
module "security_groups" {
  source = "../modules/security_groups"

  sg_name = local.name
  #devops_vpc_id   = module.devops_vpc.vpc_id
  #devops_vpc_cidr = module.devops_vpc.vpc_cidr
  app_vpc_id   = module.app_vpc.vpc_id
  app_vpc_cidr = module.app_vpc.vpc_cidr
}

# ============================================================
# 5. APPLICATION ALB
# ============================================================

module "app_alb" {
  source = "../modules/alb"

  alb_name = "collms-dev-alb-01"

  # ALB belongs to App VPC
  vpc_id = module.app_vpc.vpc_id

  # Put ALB in App VPC public subnets
  subnet_ids = values(module.app_vpc.public_subnet_ids)

  # Attach App ALB security group
  security_group_id = module.security_groups.app_alb_sg_id
}

# ============================================================
# 6. DEVOPS EC2 SERVERS
# ============================================================
# data "terraform_remote_state" "jenkins_storage" {
#   backend = "local"

#   config = {
#     path = "../jenkins_storage/terraform.tfstate"
#   }
# }
# # module "devops_ec2" {
#   source = "../modules/devops_ec2_server"

#   ec2_name          = local.name
#   subnet_id         = module.devops_vpc.private_subnet_ids["devops_private"]
#   security_group_id = module.security_groups.devops_ec2_sg_id
#   instance_type     = var.devops_ec2_instance_type

#   ec2_instances = {
#     jenkins       = "collms_jenkins_server_01"
#     security      = "collms_security_tools_server_02"
#     observability = "collms_observability_server-03"

#   }
#   jenkins_volume_id = data.terraform_remote_state.jenkins_storage.outputs.jenkins_volume_id
# }

# ============================================================
# 7. EKS
# ============================================================

module "eks" {
  source = "../modules/eks"

  cluster_name = var.eks_cluster_name
  vpc_id       = module.app_vpc.vpc_id

  subnet_ids = values(module.app_vpc.private_subnet_ids)

  node_instance_type = var.eks_node_instance_type

  node_min_size     = var.eks_node_min
  node_max_size     = var.eks_node_max
  node_desired_size = var.eks_node_desired


  eks_admin_principal_arn = var.eks_admin_principal_arn
}

# ============================================================
# 8. RDS POSTGRESQL
# ============================================================

module "rds" {
  source = "../modules/rds"

  name               = var.name
  subnet_ids         = values(module.app_vpc.database_subnet_ids)
  security_group_ids = module.security_groups.rds_sg_id

  database_name = var.db_name
  username      = var.db_username
  password      = var.db_password

  instance_class = var.db_instance_class

}