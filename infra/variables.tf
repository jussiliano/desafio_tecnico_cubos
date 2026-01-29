variable "http_port" {
  type        = number
  default     = 8080
  description = "Porta HTTP exposta no host"
}

variable "db_user" {
  type        = string
  default     = "app"
  description = "Usuário do PostgreSQL"
}

variable "db_password" {
  type        = string
  sensitive   = true
  default     = "app123"
  description = "Senha do PostgreSQL"
}

variable "db_name" {
  type        = string
  default     = "appdb"
  description = "Database inicial"
}
