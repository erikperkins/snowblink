module "minikube" {
  source = "../../modules/minikube"
}

module "argocd" {
  depends_on = [module.minikube]
  source     = "../../modules/argocd"
}

# module "cert-manager" {
#   depends_on = [module.minikube]
#   source = "../../modules/cert-manager"
# }
