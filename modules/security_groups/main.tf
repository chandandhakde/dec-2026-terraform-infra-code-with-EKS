# ------------------------------------------------------------
# DevOps EC2 SG
# ------------------------------------------------------------
# resource "aws_security_group" "devops_ec2_sg" {
#     name = "${var.sg_name}_devops_ec2_sg"
#     description = "Jenkins, GitLab, security and observability servers"
#     vpc_id = var.devops_vpc_id

#     ingress {
#         description = "Internal DevOps traffic"
#         from_port = 0
#         to_port = 65535 
#         protocol = "tcp"
#         cidr_blocks = [var.devops_vpc_cidr]
#     }

#     ingress {
#         description = "Traffic from Application VPC"
#         from_port = 0
#         to_port = 65535
#         protocol = "tcp"
#         cidr_blocks = [var.app_vpc_cidr]
#     }
    
#      ingress {
#         from_port = 22
#         to_port = 22
#         protocol = "tcp"
#         cidr_blocks = ["0.0.0.0/0"]  
#         }

#         egress {
#             from_port = 0   
#             to_port = 0
#             protocol = "-1"
#             cidr_blocks = ["0.0.0.0/0"]
#             }

#             tags = {
#                 Name = "${var.sg_name}_devops_ec2_sg"
#             }
# }

# ------------------------------------------------------------
# Application ALB SG
# ------------------------------------------------------------

    resource "aws_security_group" "app_alb_sg" {
        name = "${var.sg_name}_app_alb_sg"
        description = "Application Load Balancer security group"
        vpc_id = var.app_vpc_id

        ingress {
            description = "HTTP traffic from the world"
            from_port = 80
            to_port = 80
            protocol = "tcp"
            cidr_blocks = ["0.0.0.0/0"]
            }

        ingress {
            description = "HTTPS traffic from the world"
            from_port = 443
            to_port = 443   
            protocol = "tcp"
            cidr_blocks = ["0.0.0.0/0"]
        }

        egress {
            from_port = 0
            to_port = 0
            protocol = "-1"
            cidr_blocks = ["0.0.0.0/0"]
        }

        tags = {
            Name = "${var.sg_name}_app_alb_sg"
        }
    }


# ------------------------------------------------------------
# EKS SG
# ------------------------------------------------------------
resource "aws_security_group" "eks_sg" {
    name = "${var.sg_name}_eks_sg"
    description = "EKS security group"
    vpc_id = var.app_vpc_id

    ingress {
        description = "Application ALB to EKS"
        from_port = 80
        to_port = 65535
        protocol = "tcp"
        security_groups = [aws_security_group.app_alb_sg.id]
        }

        ingress {
            description = "Application VPC internal traffic"
            from_port = 0
            to_port = 65535 
            protocol = "tcp"
            cidr_blocks = [var.app_vpc_cidr]
        }

        egress {
            from_port = 0
            to_port = 0
            protocol = "-1"
            cidr_blocks = ["0.0.0.0/0"]
            }

            tags = {
                Name = "${var.sg_name}_eks_sg"
            }
}

# ------------------------------------------------------------
# RDS SG
# ------------------------------------------------------------

resource "aws_security_group" "rds_sg" {
    name = "${var.sg_name}_rds_sg"
    description = "PostgreSQL access from application layer"
    vpc_id = var.app_vpc_id

    ingress {
        description = "PostgreSQL from EKS"
        from_port = 5432
        to_port = 5432
        protocol = "tcp"
        security_groups = [aws_security_group.eks_sg.id]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    
    tags = {
        Name = "${var.sg_name}_rds_sg"
    }
}




    