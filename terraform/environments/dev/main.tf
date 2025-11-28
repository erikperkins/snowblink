module "minikube" {
  source = "../../modules/minikube"
}

module "argocd" {
  source = "../../modules/argocd"
}