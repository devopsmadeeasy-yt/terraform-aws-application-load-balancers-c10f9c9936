mock_provider "aws" {}

variables {
  vpc_id = "vpc-0123456789abcdef0"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1", "subnet-0123456789abcdef2"]
  client_cidr = "10.42.0.0/16"
  target_sg_id = "sg-0123456789abcdef0"
  targets = { a = "10.42.11.10", b = "10.42.12.10", c = "10.42.13.10" }
}

run "routing_contract" {
  command = plan
  assert {
    condition = (
      aws_lb.web.internal &&
      aws_lb.web.load_balancer_type == "application" &&
      length(aws_lb.web.subnets) == 3 &&
      aws_lb_target_group.web.target_type == "ip" &&
      aws_lb_listener.http.port == 80 &&
      aws_lb_listener.http.default_action[0].type == "forward" &&
      length(aws_lb_target_group_attachment.web) == 3
    )
    error_message = "Expected an internal three-subnet ALB forwarding to three IP targets."
  }
}

run "health_contract" {
  command = plan
  assert {
    condition = (
      aws_lb_target_group.web.health_check[0].path == "/health" &&
      aws_lb_target_group.web.health_check[0].matcher == "200" &&
      aws_vpc_security_group_ingress_rule.client.cidr_ipv4 == var.client_cidr &&
      aws_vpc_security_group_ingress_rule.target.security_group_id == var.target_sg_id &&
      aws_vpc_security_group_ingress_rule.target.from_port == 80 &&
      aws_vpc_security_group_egress_rule.target.referenced_security_group_id == var.target_sg_id
    )
    error_message = "Expected a health check and scoped HTTP security rules."
  }
}
