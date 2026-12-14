variable "cluster_name" {
    type = string
}

variable "vpc_id" {
    type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "node_instance_type" {
  type = string
}

variable "node_min_size" {
  type = number
}

variable "node_max_size" {
  type = number
}

variable "node_desired_size" {
  type = number
}



variable "eks_admin_principal_arn" {
  description = "IAM principal allowed to administer EKS"
  type        = string
}