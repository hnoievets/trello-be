# 1. Group subnets for Redis
resource "aws_elasticache_subnet_group" "redis" {
  name       = "redis-private-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

# 2. Security Group
resource "aws_security_group" "redis_sg" {
  name   = "redis-sg"
  vpc_id = data.aws_vpc.trello-vpc.id

  ingress {
    from_port       = var.redis_port
    to_port         = var.redis_port
    protocol        = "tcp"
    security_groups = [aws_security_group.app_runner_sg.id]
  }
}

# 3. The Redis Cluster (Single Node)
resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "app-cache"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  port                 = var.redis_port
  subnet_group_name    = aws_elasticache_subnet_group.redis.name
  security_group_ids   = [aws_security_group.redis_sg.id]
}
