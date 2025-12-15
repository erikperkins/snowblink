provider "kubernetes" {
  config_path = "~/.kube/config"
  host = "https://${minikube_cluster.glint.static_ip}:8443"
}
