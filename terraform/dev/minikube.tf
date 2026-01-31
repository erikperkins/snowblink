resource "minikube_cluster" "snowblink" {
  driver = "docker"
  cluster_name = "snowblink"
  static_ip = "192.168.69.2"
  nodes = 1
  cpus = 16
  gpus = "nvidia"
  memory = "no-limit"
  keep_context = false
  delete_on_failure = true
  wait = ["all"]
  addons = [
    "default-storageclass",
    "storage-provisioner",
    "metallb"
  ]

  provisioner local-exec {
    command = "minikube profile ${self.cluster_name}"
  }

  provisioner local-exec {
    command = "./configure.sh"
  }
}
