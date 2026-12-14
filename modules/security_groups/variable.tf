    variable "sg_name" {
        type        = string
        description = "Name of the security group"
    }

    # variable "devops_vpc_id" {
    #     type        = string
    #     description = "ID of the DevOps VPC"
    # }

    variable "app_vpc_id" {
        type        = string
        description = "ID of the Application VPC"
    }

    # variable "devops_vpc_cidr" {
    #     type        = string
    #     description = "CIDR block of the DevOps VPC"
    # }

    variable "app_vpc_cidr" {
        type        = string
        description = "CIDR block of the Application VPC"
    }