#A DB subnet group tells RDS:
#"These are the subnets where you are allowed to place the database."

resource "aws_db_subnet_group" "this" {
   name = "${var.name}_subnet_group"
   subnet_ids = var.subnet_ids

   tags = {
     Name = "${var.name}_subnet_group"
   }
}


# This creates the actual RDS database.
# You don't have to install PostgreSQL manually on an EC2.

# AWS manages:

# PostgreSQL
# Backups
# Patching
# Storage
# Database infrastructure
resource "aws_db_instance" "this" {
    #This is the identifier/name of your RDS instance.
  identifier = var.name

    #This tells AWS:Use PostgreSQL.
  engine = "postgres"

  #This controls the database machine size.
  instance_class = var.instance_class

  allocated_storage = 20

  #RDS can automatically increase storage up to:50
  max_allocated_storage = 50

  #It provides good general-purpose performance for your application database.
  storage_type = "gp3"

  #This encrypts the RDS storage.This is an important security best practice.
  storage_encrypted = true

  db_name = var.database_name

  #Creates the database user.
  username = var.username

  #Sets the database password.
#For a real production project, don't keep the password directly in tfvars or plain Terraform configuration. 
#Use AWS Secrets Manager or another secure secret-management approach.
  password = var.password

  #PostgreSQL normally uses:
  port = 5432

    #it creates a standby database in another Availability Zone for high availability.
  multi_az = true

  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.security_group_ids]

  publicly_accessible = false

  backup_retention_period = 0

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = var.name
  }
}
