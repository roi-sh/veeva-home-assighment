terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
      configuration_aliases = [kubernetes]
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
      configuration_aliases = [helm]
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}