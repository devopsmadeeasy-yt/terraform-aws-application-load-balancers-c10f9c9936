resource "aws_lb_target_group" "web" {
  name        = "dme-dev-web"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  health_check {
    path    = "/health"
    matcher = "200"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  for_each         = var.targets
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = each.value
  port             = 80
}
