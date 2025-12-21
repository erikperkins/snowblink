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


resource "kubernetes_namespace" "secrets" {
  depends_on = [minikube_cluster.glint]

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
    CONSOLE_ACCESS_KEY = yamldecode(file("../../secrets.yaml")).minio.mlflow.CONSOLE_ACCESS_KEY
    CONSOLE_SECRET_KEY = yamldecode(file("../../secrets.yaml")).minio.mlflow.CONSOLE_SECRET_KEY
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
    CONSOLE_ACCESS_KEY = yamldecode(file("../../secrets.yaml")).minio.loki.CONSOLE_ACCESS_KEY
    CONSOLE_SECRET_KEY = yamldecode(file("../../secrets.yaml")).minio.loki.CONSOLE_SECRET_KEY
  }

  immutable = true
}


resource "kubernetes_secret" "airflow-ssh-secret" {
  depends_on = [kubernetes_namespace.secrets]

  metadata {
    name = "airflow-ssh-secret"
    namespace = "secrets"
    annotations = {
      "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-auto-enabled" = "true"
      "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "airflow"
      "reflector.v1.k8s.emberstack.com/reflection-auto-namespaces" = "airflow"
    }
  }

  data = {
    gitSshKey = file("~/.ssh/id_ed25519")
  }

  immutable = true
}
