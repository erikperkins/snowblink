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


resource "kubernetes_namespace" "secrets" {
  depends_on = [minikube_cluster.rag]

  metadata {
    name = "secrets"
  }
}


resource "kubernetes_secret" "huggingface" {
  depends_on = [kubernetes_namespace.secrets]

  metadata {
    name = "huggingface"
    namespace = "secrets"
    annotations = {
      "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-auto-enabled" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "vllm"
      "reflector.v1.k8s.emberstack.com/reflection-auto-namespaces" = "vllm"
    }
  }

  data = {
    token = yamldecode(file("../../secrets.yaml")).huggingface.token
  }

  immutable = true
}


resource "kubernetes_secret" "mlflow" {
  depends_on = [kubernetes_namespace.secrets]

  metadata {
    name = "mlflow"
    namespace = "secrets"
    annotations = {
      "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-auto-enabled" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "minio"
      "reflector.v1.k8s.emberstack.com/reflection-auto-namespaces" = "minio"
    }
  }

  data = {
    CONSOLE_ACCESS_KEY =  yamldecode(file("../../secrets.yaml")).minio.mlflow.CONSOLE_ACCESS_KEY
    CONSOLE_SECRET_KEY =  yamldecode(file("../../secrets.yaml")).minio.mlflow.CONSOLE_SECRET_KEY
  }

  immutable = true
}


resource "kubernetes_secret" "loki" {
  depends_on = [kubernetes_namespace.secrets]

  metadata {
    name = "loki"
    namespace = "secrets"
    annotations = {
      "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-auto-enabled" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "minio"
      "reflector.v1.k8s.emberstack.com/reflection-auto-namespaces" = "minio"
    }
  }

  data = {
    CONSOLE_ACCESS_KEY =  yamldecode(file("../../secrets.yaml")).minio.loki.CONSOLE_ACCESS_KEY
    CONSOLE_SECRET_KEY =  yamldecode(file("../../secrets.yaml")).minio.loki.CONSOLE_SECRET_KEY
  }

  immutable = true
}