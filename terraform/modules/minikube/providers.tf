provider "kubernetes" {
  config_path = "~/.kube/config"
  host = "https://${minikube_cluster.rag.static_ip}:8443"
}
