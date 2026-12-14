resource "aws_lb" "this" {
  name = var.alb_name

   # false = internet-facing ALB
  internal = false
  load_balancer_type = "application"

  security_groups = [var.security_group_id]
  subnets = var.subnet_ids
  
    # Allow ALB to be deleted
  enable_deletion_protection = false    

  tags = {
    Name = var.alb_name
  }
}

resource "aws_lb_target_group" "app" {
    name = "${var.alb_name}-tg"

     # Application port
    port = 80

    # ALB uses HTTP to reach the application
    protocol = "HTTP"

     # Send traffic to target IPs (EKS Pods)
    target_type = "ip"

     # Target group belongs to App VPC
    vpc_id = var.vpc_id

     
     # Check whether the application is healthy
    health_check {
        enabled = true
        path = "/"
        protocol = "HTTP"
        }
    tags = {
        Name = "${var.alb_name}-tg"
    }
}

resource "aws_lb_listener" "http" {
      # Attach listener to our ALB
    load_balancer_arn = aws_lb.this.arn
    port = 80

    # Accept HTTP requests
    protocol = "HTTP"

      # Forward requests to application target group
    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.app.arn
    }
}