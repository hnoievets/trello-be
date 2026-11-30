variable "vpc_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "ips" {
  type    = tuple([string])
  sensitive = true
}

variable "path_to_pub_key" {
  type = string
}

variable "db_port" {
  type = number
}


