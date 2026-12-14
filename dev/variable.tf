variable "provider_region" {
  type        = string
  description = "aws region "
}

variable "project_name" {
  type        = string
  description = "project name"
}

variable "env_name" {
  type        = string
  description = "environment name"
}

# -------------------------
# DevOps VPC
# -------------------------

# variable "devops_vpc_name" {
#   type = string
# }
# variable "devops_vpc_cidr" {
#   type = string
# }
# variable "devops_public_subnet" {
#   type = object({
#     cidr = string
#     az   = string
#     name = string
#   })
# }
# variable "devops_private_subnet" {
#   type = object({
#     cidr = string
#     az   = string
#     name = string
#   })
# }

# -------------------------
# Application VPC
# -------------------------

variable "app_vpc_name" {
  type = string
}
variable "app_vpc_cidr" {
  type = string
}

variable "app_public_subnets" {
  type = map(object({
    cidr = string
    az   = string
    name = string
  }))

}

variable "app_private_subnets" {
  type = map(object({
    cidr = string
    az   = string
    name = string
  }))

}

variable "app_db_subnets" {
  type = map(object({
    cidr = string
    az   = string
    name = string
  }))

}

# -------------------------
# EC2
# -------------------------
# variable "devops_ec2_instance_type" {
#   type = string

# }



# -------------------------
# EKS
# -------------------------

variable "eks_cluster_name" {
  type = string
}

variable "eks_node_instance_type" {
  type = string

}

variable "eks_node_min" {
  type = number

}

variable "eks_node_max" {
  type = number

}

variable "eks_node_desired" {
  type = number

}


# -------------------------
# RDS
# -------------------------
variable "name" {
  type = string
}

variable "db_name" {
  type = string

}

variable "db_username" {
  type = string

}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_instance_class" {
  type = string

}


variable "eks_admin_principal_arn" {
  description = "IAM user ARN allowed to administer EKS"
  type        = string
}