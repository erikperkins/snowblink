module "minikube" {
  source = "../../modules/minikube"
}

module "argocd" {
  depends_on = [module.minikube]
  source = "../../modules/argocd"
}