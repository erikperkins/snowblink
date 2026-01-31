provider "aws" {
  profile = "terraform"
  region  = "us-east-1"
}


provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = aws_eks_cluster.snowblink.arn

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


provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}