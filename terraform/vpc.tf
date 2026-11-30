# Create Private Subnets in two different AZs
resource "aws_subnet" "private_1" {
  vpc_id            = data.aws_vpc.trello-vpc.id
  cidr_block        = "172.31.48.0/20"
  availability_zone = "${var.aws_region}a"
  tags              = { Name = "private-1" }
}

resource "aws_subnet" "private_2" {
  vpc_id            = data.aws_vpc.trello-vpc.id
  cidr_block        = "172.31.64.0/20"
  availability_zone = "${var.aws_region}b"
  tags              = { Name = "private-2" }
}

# Create a Private Route Table
resource "aws_route_table" "private" {
  vpc_id = data.aws_vpc.trello-vpc.id
  tags   = { Name = "private-rt" }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}
