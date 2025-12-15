resource "helm_release" "cert-manager" {
  repository = "https://charts.jetstack.io"
  chart = "cert-manager"
  version = "v1.19.1"
  name = "cert-manager"
  namespace = "cert-manager"
  create_namespace = true
  cleanup_on_fail = true
}