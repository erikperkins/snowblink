terraform {
  required_providers {
    aws = {
      source  = "registry.terraform.io/hashicorp/aws"
      version = "~> 6.27"
    }
    helm = {
      source = "hashicorp/helm"
      version = "~> 3.1.1"
    }
  }
}