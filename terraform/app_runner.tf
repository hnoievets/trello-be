resource "aws_apprunner_vpc_connector" "connector" {
  vpc_connector_name = "app-connector"
  subnets            = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  security_groups    = [aws_security_group.app_runner_sg.id]
}

resource "aws_security_group" "app_runner_sg" {
  name   = "app-runner-egress"
  vpc_id = data.aws_vpc.trello-vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_apprunner_service" "trello_apprunner" {
  service_name = "trello-backend"

  source_configuration {
    authentication_configuration {
      access_role_arn = aws_iam_role.apprunner_access_role.arn
    }

    auto_deployments_enabled = true

    image_repository {
      image_identifier      = "${aws_ecr_repository.trello_ecr.repository_url}:latest"
      image_repository_type = "ECR"

      image_configuration {
        port = var.port

        runtime_environment_variables = {
          NODE_ENV          = var.node_env
          SWAGGER_TITLE     = var.swagger_title
          FALLBACK_LANGUAGE = var.fallback_language

          DB_DIALECT = aws_db_instance.mysql.engine
          DB_HOST    = aws_db_instance.mysql.address
          DB_PORT    = var.db_port
          DB_NAME    = var.db_name

          JWT_EXPIRES_IN = var.jwt_expires_in

          REDIS_HOST   = aws_elasticache_cluster.redis.cache_nodes[0].address
          REDIS_PORT   = var.redis_port
          REDIS_DB     = var.redis_db
          REDIS_PREFIX = var.redis_prefix

          CORS_ORIGINS = jsonencode([var.frontend_url])
          FRONTEND_URL = var.frontend_url

          AWS_SES_REGION    = var.aws_region
          AWS_SES_FROM_MAIL = aws_ses_email_identity.trello_email.email

          AWS_S3_REGION             = var.aws_region
          AWS_S3_URL_EXPIRES_IN_SEC = var.aws_s3_url_expires_in_sec
          AWS_S3_BUCKET_NAME        = aws_s3_bucket.trello_bucket_frankfurt.bucket
        }


        runtime_environment_secrets = {
          DB_USER        = "${aws_secretsmanager_secret.secrets.arn}:DB_USER::"
          DB_PASSWORD    = "${aws_secretsmanager_secret.secrets.arn}:DB_PASSWORD::"
          JWT_SECRET     = "${aws_secretsmanager_secret.secrets.arn}:JWT_SECRET::"
          REDIS_PASSWORD = "${aws_secretsmanager_secret.secrets.arn}:REDIS_PASSWORD::"
        }
      }
    }
  }

  network_configuration {
    egress_configuration {
      egress_type       = "VPC"
      vpc_connector_arn = aws_apprunner_vpc_connector.connector.arn
    }
  }

  instance_configuration {
    instance_role_arn = aws_iam_role.apprunner_instance_role.arn
    cpu               = "1024"
    memory            = "2048"
  }
}

# Roles
resource "aws_iam_role" "apprunner_access_role" {
  name = "apprunner-ecr-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "build.apprunner.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecr_pull" {
  role       = aws_iam_role.apprunner_access_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSAppRunnerServicePolicyForECRAccess"
}

# 2. Instance Role
resource "aws_iam_role" "apprunner_instance_role" {
  name = "apprunner-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "tasks.apprunner.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "app_permissions" {
  name = "trello-app-permissions"
  role = aws_iam_role.apprunner_instance_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowS3Actions"
        Effect   = "Allow"
        Action   = ["s3:*"]
        Resource = ["${aws_s3_bucket.trello_bucket_frankfurt.arn}/*"]
      },
      {
        Sid      = "AllowSESActions"
        Effect   = "Allow"
        Action   = ["ses:SendEmail", "ses:SendRawEmail"]
        Resource = ["*"]
      },
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = [aws_secretsmanager_secret.secrets.arn]
      }
    ]
  })
}
