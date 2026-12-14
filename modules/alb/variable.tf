variable "alb_name" {
    type = string
    description = "The name of the Application Load Balancer"
}

variable "vpc_id" {
    type = string
    description = "The ID of the VPC where the ALB will be created"
}

variable "subnet_ids" {
    type = list(string)
    description = "A list of subnet IDs where the ALB will be deployed"
}

variable "security_group_id" {
    type = string
    description = "The ID of the security group to associate with the ALB"
}