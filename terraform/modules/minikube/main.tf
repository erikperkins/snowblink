resource "minikube_cluster" "rag" {
  driver = "docker"
  cluster_name = "rag"
  static_ip = "192.168.69.2"
  nodes = 1
  cpus = 12
  gpus = "nvidia"
  memory = "24g"
  keep_context = false
  delete_on_failure = true
  addons = [
    "dashboard",
    "default-storageclass",
    "metallb",
    "metrics-server",
    "nvidia-device-plugin",
    "storage-provisioner"
  ]

  provisioner local-exec {
    command = <<-EOF
    expect << DOC
    spawn minikube --profile ${self.cluster_name} addons configure metallb
    expect "Enter Load Balancer Start IP:" { send "${replace(self.static_ip, "/\\.2$/", ".32")}\r" }
    expect "Enter Load Balancer End IP:" { send "${replace(self.static_ip, "/\\.2$/", ".64")}\r" }
    expect eof
    DOC
    EOF
  }
}
