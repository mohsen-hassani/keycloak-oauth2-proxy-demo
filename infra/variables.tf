variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  description = "Environment label (e.g. production, staging)"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Short project name used as a prefix for all resource names"
  type        = string
  default     = "sso-auth"
}

variable "instance_type" {
  description = "EC2 instance type — t3.medium is the minimum for Keycloak"
  type        = string
  default     = "t3.medium"
}

