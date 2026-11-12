# S3 Gateway Endpoint
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = data.aws_vpc.trello-vpc.id
  service_name      = "com.amazonaws.eu-central-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}

# # SES API Interface Endpoint (For the SDK/HTTPS)
# resource "aws_vpc_endpoint" "ses_api" {
#   vpc_id              = data.aws_vpc.trello-vpc.id
#   service_name        = "com.amazonaws.eu-central-1.email"
#   vpc_endpoint_type   = "Interface"
#   subnet_ids          = [aws_subnet.private_1.id, aws_subnet.private_2.id]
#   security_group_ids  = [aws_security_group.endpoint_sg_api.id]
#   private_dns_enabled = true
# }
#
# resource "aws_security_group" "endpoint_sg_api" {
#   name   = "ses-api-endpoint-sg"
#   vpc_id = data.aws_vpc.trello-vpc.id
#
#   ingress {
#     from_port       = 443
#     to_port         = 443
#     protocol        = "tcp"
#     security_groups = [aws_security_group.app_runner_sg.id]
#   }
# }
