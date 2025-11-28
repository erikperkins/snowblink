provider "minikube" {
  kubernetes_version = "v1.34.0"
}

provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = rag
}

provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}