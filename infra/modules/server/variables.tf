variable "project_name" {
  description = "Project name prefix for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment label"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type — t2.micro and t3.micro are Free Tier eligible"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t3.small"], var.instance_type)
    error_message = "Only t2.micro, t3.small and t3.micro are Free Tier eligible instance types."
  }
}

