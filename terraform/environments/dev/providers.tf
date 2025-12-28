provider "minikube" {
  kubernetes_version = "v1.34.0"
}

provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}

provider "aws" {
  profile = "terraform"
  region  = "us-east-1"
}