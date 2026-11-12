variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

# App envs
variable "node_env" {
  type    = string
  default = "dev"
}

variable "swagger_title" {
  type    = string
  default = "Trello"
}

variable "fallback_language" {
  type    = string
  default = "en"
}

variable "db_name" {
  type    = string
  default = "trello"
}

variable "db_password" {
  type      = string
  default   = "password"
  sensitive = true
}

variable "db_user" {
  type      = string
  default   = "root"
  sensitive = true
}

variable "db_port" {
  type    = number
  default = 3306
}

variable "redis_password" {
  type      = string
  sensitive = true
  default   = " "
}

variable "redis_db" {
  default = 0
}

variable "redis_port" {
  type    = number
  default = 6379
}

variable "redis_prefix" {
  type    = string
  default = "prefix_"
}

variable "frontend_url" {
  type = string
}

variable "port" {
  type    = number
  default = 3000
}

variable "jwt_secret" {
  type    = string
  default = "secret"
}

variable "jwt_expires_in" {
  type    = number
  default = 43200000
}

variable "aws_s3_url_expires_in_sec" {
  type    = number
  default = 1800
}

# # Bastion tunnel
# variable "bastion_path_to_pub_key" {
#   type    = string
#   default = ""
# }
#
# variable "ip" {
#   type    = string
#   default = ""
# }

variable "ses_email" {
  type = string
}
