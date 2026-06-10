terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }

  # Uncomment to store state remotely (recommended for team/production):
  # backend "s3" {
  #   bucket = "your-tfstate-bucket"
  #   key    = "sso-auth/terraform.tfstate"
  #   region = "eu-central-1"
  # }
}
