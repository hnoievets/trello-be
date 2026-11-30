resource "aws_secretsmanager_secret" "secrets" {
  name        = "trello-credentials"
  description = "Connection string for the Trello NestJS backend"

  recovery_window_in_days = 0
}


resource "aws_secretsmanager_secret_version" "db_secret_val" {
  secret_id = aws_secretsmanager_secret.secrets.id
  secret_string = jsonencode({
    DB_USER        = var.db_user
    DB_PASSWORD    = var.db_password
    JWT_SECRET     = var.jwt_secret
    REDIS_PASSWORD = var.redis_password
  })
}
