variable "region" {
  default = "us-west-1"
}

variable "vpc_id" {
  description = "VPC ID to deploy resources into"
}

variable "subnet_id" {
  description = "A public subnet ID in the VPC"
}

variable "docker_image_uri" {
  description = "Full ECR image URI for the app container (e.g. 123456789.dkr.ecr.us-west-1.amazonaws.com/heart-attack-predictor:latest)"
}

variable "postgres_arn" {
  description = "ARN of the RDS Postgres instance created in part2"
}

variable "db_host" {
  description = "RDS endpoint hostname (output from part2)"
}

variable "db_port" {
  default     = "5432"
  description = "RDS Postgres port"
}

variable "db_username" {
  description = "Postgres master username"
}

variable "db_password" {
  description = "Postgres master password"
  sensitive   = true
}

variable "db_name" {
  default     = "postgres"
  description = "Postgres database name"
}
