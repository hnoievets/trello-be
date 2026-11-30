output "db_host" {
  value = aws_db_instance.mysql.address
}

output "redis_host" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "app_url" {
  value = aws_apprunner_service.trello_apprunner.service_url
}
