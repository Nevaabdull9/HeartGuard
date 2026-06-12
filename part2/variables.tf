variable "region" {
  default = "us-west-1"
}

variable "vpc_id" {
  description = "VPC ID to deploy resources into"
}

variable "subnet_id" {
  description = "A public subnet ID in the VPC (us-west-1a)"
}

variable "subnet_id_2" {
  description = "A second public subnet ID in a different AZ (e.g. us-west-1b)"
}

variable "db_username" {
  description = "Master username for the RDS Postgres instance"
}

variable "db_password" {
  description = "Master password for the RDS Postgres instance"
  sensitive   = true
}