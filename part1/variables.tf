variable "region" {
    default = "us-west-1"
}

variable "account_id" {
  description = "Your AWS account ID"
}

variable "vpc_id" {
  description = "VPC ID to deploy resources into"
}

variable "subnet_id" {
  description = "List of subnet IDs for the SageMaker domain"
  type        = list(string)
}

variable "domain_name" {
    default = "HeartAttackDomain"
}

variable "user_profile_name" {
    default = "heart-attack-user"
}

variable "bucket_name" {
  default = "prj-03-bucket-sa"
}
