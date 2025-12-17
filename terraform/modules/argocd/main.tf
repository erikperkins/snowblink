resource "helm_release" "argocd" {
  repository = "https://argoproj.github.io/argo-helm"
  chart = "argo-cd"
  version = "9.1.7"
  name = "argocd"
  namespace = "argocd"
  create_namespace = true
  cleanup_on_fail = true

  set = [
    {
      name = "crds.keep"
      value = false
    },
    {
      name = "global.image.tag"
      value = "v3.3.0-rc1"
    },
    {
      name = "global.domain"
      value = "argocd.k8s.local"
    },
    {
      name = "server.certificate.enabled"
      value = false
    },
    {
      name = "server.ingress.enabled"
      value = false
    },
    {
      name = "server.extraArgs[0]"
      value = "--insecure"
    },
    {
      name = "configs.cm.exec\\.enabled"
      value = true
    }
  ]
}