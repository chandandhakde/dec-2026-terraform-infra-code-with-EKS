variable "name" {
  type = string
}

variable "subnet_ids" {
    type = list(string)
}

variable "security_group_ids" {
  type = string
}

variable "database_name" {
  type = string
}

variable "username" {
  type = string
}

variable "password" {
  type = string
  sensitive = true
}

variable "instance_class" {
  type = string
}