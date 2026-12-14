
# # Get the latest Amazon Linux 2023 AMI
# data "aws_ssm_parameter" "amazon_linux_2023_ami" {
#   name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
# }

# resource "aws_instance" "this" {
#   for_each = var.ec2_instances

#   ami                         = data.aws_ssm_parameter.amazon_linux_2023_ami.value
#   instance_type               = var.instance_type
#   subnet_id                   = var.subnet_id
#   vpc_security_group_ids      = [var.security_group_id]
#   associate_public_ip_address = false

#   metadata_options {
#     http_endpoint = "enabled"
#     http_tokens   = "required"
#   }

#   # Configure Jenkins automatically on newly created Jenkins EC2.
#   user_data = each.key == "jenkins" ? templatefile(
#     "${path.module}/jenkins_bootstrap.sh.tftpl",
#     {
#       jenkins_volume_id = var.jenkins_volume_id
#     }
#   ) : null

#   user_data_replace_on_change = false

#   tags = {
#     Name = each.value
#     Role = each.key
#   }
# }

# # Attach the existing persistent EBS volume only to Jenkins.
# resource "aws_volume_attachment" "jenkins_data" {
#   device_name = "/dev/sdf"
#   volume_id   = var.jenkins_volume_id
#   instance_id = aws_instance.this["jenkins"].id
# }
