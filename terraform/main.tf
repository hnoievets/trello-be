provider "aws" {
  region = var.aws_region
}

data "aws_vpc" "trello-vpc" {
  id = "vpc-063c903b417deb5aa"
}

# module "bastion_tunnel" {
#   source = "./modules/bastion"
#
#   count = var.bastion_path_to_pub_key == "" ? 0 : 1
#
#   path_to_pub_key   = var.bastion_path_to_pub_key
#   db_port           = var.db_port
#   ips               = ["${var.ip}/32"]
#   security_group_id = aws_security_group.rds_sg.id
#   vpc_id            = data.aws_vpc.trello-vpc.id
# }
#
# output "expose_msql" {
#   description = "Command to open the tunnel manually if not using Workbench"
#   value = (
#     var.bastion_path_to_pub_key != ""
#     ? "ssh -i ${trimsuffix(var.bastion_path_to_pub_key, ".pub")} -L 3307:${aws_db_instance.mysql.address}:3306 ec2-user@${module.bastion_tunnel[0].public_ip} -N"
#     : "N/A"
#   )
# }
