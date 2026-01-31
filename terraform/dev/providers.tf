provider "aws" {
  profile = "terraform"
  region  = "us-east-1"
}


provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}


provider "kubernetes" {
  config_path = "~/.kube/config"
  host = "https://${minikube_cluster.snowblink.static_ip}:8443"

  ignore_annotations = [
    "argocd\\.argoproj\\.io\\/tracking-id"
  ]

  ignore_labels = [
    "app\\.kubernetes\\.io\\/instance",
    "app\\.kubernetes\\.io\\/managed-by",
    "app\\.kubernetes\\.io\\/name",
    "helm\\.sh\\/chart"
  ]
}


provider "minikube" {
  kubernetes_version = "v1.34.0"
}


provider "tls" {}