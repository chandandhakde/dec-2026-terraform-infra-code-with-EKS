variable "vpc_cidr" {
    type = string
}
variable "vpc_name" {
    type = string  
}

variable "public_subnets" {
  type = map(object({
    cidr  = string
    az    = string
    name  = string
  }))
}

variable "private_subnets" {
  type = map(object({
    cidr  = string
    az    = string
    name  = string
  }))
}

variable "database_prv_subnets" {
  type = map(object({
    cidr  = string
    az    = string
    name  = string
  }))
  
}