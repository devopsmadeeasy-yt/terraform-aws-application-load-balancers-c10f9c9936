resource "aws_lb" "web" {
  name               = "dme-dev-web"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids
  tags               = { Environment = "dev" }
}
