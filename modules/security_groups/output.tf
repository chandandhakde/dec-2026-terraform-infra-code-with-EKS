# output "devops_ec2_sg_id" {
#   value = aws_security_group.devops_ec2_sg.id
# }

output "app_alb_sg_id" {
  value = aws_security_group.app_alb_sg.id
}

output "eks_sg_id" {
  value = aws_security_group.eks_sg.id
}

output "rds_sg_id" {
  value = aws_security_group.rds_sg.id
}