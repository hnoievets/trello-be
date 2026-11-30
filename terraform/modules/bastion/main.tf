/*
Command to open the tunnel manually
ssh -i path_to_key -L 3307:${db_address}:3306 ec2-user@${tunnel.public_ip} -N
*/

resource "aws_security_group" "bastion_sg" {
  name        = "bastion-ssh-sg"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ips
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group_rule" "allow_bastion" {
  security_group_id        = var.security_group_id
  source_security_group_id = aws_security_group.bastion_sg.id
  type                     = "ingress"
  protocol                 = "tcp"
  from_port                = var.db_port
  to_port                  = var.db_port
}

data "aws_subnet" "public_1" {
  id = "subnet-0260eceb8064c446f"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_key_pair" "pub_key" {
  key_name   = "bastion-key"
  public_key = file(var.path_to_pub_key)
}

resource "aws_instance" "ec2" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"

  subnet_id                   = data.aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.bastion_sg.id]
  key_name                    = aws_key_pair.pub_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "trello-bastion"
  }
}
