# ============================================================
# DEVOPS VPC
# ============================================================
# output "devops_vpc_id" {
#   value = module.devops_vpc.vpc_id
# }

# output "devops_vpc_cidr" {
#   value = module.devops_vpc.vpc_cidr
# }

# output "devops_public_subnet_ids" {
#   value = module.devops_vpc.public_subnet_ids
# }

# ============================================================
# APPLICATION VPC
# ============================================================

output "app_vpc_id" {
  value = module.app_vpc.vpc_id
}
output "app_vpc_cidr" {
  value = module.app_vpc.vpc_cidr
}

output "app_public_subnet_ids" {
  value = module.app_vpc.public_subnet_ids
}
output "app_private_subnet_ids" {
  value = module.app_vpc.private_subnet_ids
}
output "app_database_subnet_ids" {
  value = module.app_vpc.database_subnet_ids
}

# ============================================================
# OTHER RESOURCES
# ============================================================

# output "vpc_peering_id" {
#   value = module.vpc_peering.peering_id
# }

output "app_alb_dns_name" {
  value = module.app_alb.alb_dns_name
}

output "eks_cluster_name" {
  value = module.eks.cluster_name

}

output "eks_cluster_endpoint" {
  value     = module.eks.cluster_endpoint
  sensitive = true
}

output "rds_endpoint" {
  value     = module.rds.endpoint
  sensitive = true
}