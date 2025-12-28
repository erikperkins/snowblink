resource "minikube_cluster" "glint" {
  driver = "docker"
  cluster_name = "glint"
  static_ip = "192.168.69.2"
  nodes = 1
  cpus = 16
  gpus = "nvidia"
  memory = "28g"
  keep_context = false
  delete_on_failure = true
  wait = ["all"]
  addons = [
    "dashboard",
    "default-storageclass",
    "metallb",
    "metrics-server",
    "nvidia-device-plugin",
    "storage-provisioner"
  ]

  provisioner local-exec {
    command = "minikube profile ${self.cluster_name}"
  }

  provisioner local-exec {
    command = "/configure.sh"
  }
}
