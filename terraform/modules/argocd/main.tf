resource "helm_release" "argocd" {
  repository = "https://argoproj.github.io/argo-helm"
  chart = "argo-cd"
  version = "9.1.7"
  name = "argocd"
  namespace = "argocd"
  create_namespace = true
  cleanup_on_fail = true
  wait            = false

  values = [yamlencode(yamldecode(file("../../../argocd/values.yaml")))]

  set = [
    {
      name = "configs.repositories.glint.sshPrivateKey"
      value = sensitive(file("~/.ssh/id_ed25519"))
    }
  ]

  provisioner "local-exec" {
    command = <<-DOC
    curl -sSL -o argocd-cli https://github.com/argoproj/argo-cd/releases/download/${self.metadata.app_version}/argocd-linux-amd64
    install -m 755 argocd-cli ~/.local/bin/argocd
    rm argocd-cli
    DOC
  }

  provisioner "local-exec" {
    command = "kubectl apply -f ../../../argocd/glint.yaml"
  }

  provisioner "local-exec" {
    command = "kubectl apply -f ../../../argocd/apps/apps.yaml"
  }
}
