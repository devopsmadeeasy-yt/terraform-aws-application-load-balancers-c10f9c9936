variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "client_cidr" { type = string }
variable "target_sg_id" { type = string }
variable "targets" { type = map(string) }
