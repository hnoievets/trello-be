# 1. Group the private subnets for RDS
resource "aws_db_subnet_group" "mysql" {
  name       = "mysql-private-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

# 2. Security Group (Open port for App Runner)
resource "aws_security_group" "rds_sg" {
  name   = "rds-mysql-sg"
  vpc_id = data.aws_vpc.trello-vpc.id
}

resource "aws_security_group_rule" "ingress_apprunner_to_rds" {
  from_port                = var.db_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.rds_sg.id
  source_security_group_id = aws_security_group.app_runner_sg.id
  to_port                  = var.db_port
  type                     = "ingress"
}

# 3. The RDS Instance
resource "aws_db_instance" "mysql" {
  identifier             = "trello-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = var.db_name
  username               = var.db_user
  password               = var.db_password
  port                   = var.db_port
  db_subnet_group_name   = aws_db_subnet_group.mysql.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false
}
