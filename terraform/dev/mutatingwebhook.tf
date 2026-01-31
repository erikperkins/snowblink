resource "tls_private_key" "webhook" {
  algorithm = "RSA"
  rsa_bits = 2048
}


resource "tls_cert_request" "webhook" {
  private_key_pem = tls_private_key.webhook.private_key_pem
  dns_names = ["mutatingwebhook", "mutatingwebhook.kube-system", "mutatingwebhook.kube-system.svc"]

  subject {
    common_name = "system:node:mutatingwebhook.kube-system.svc"
    organizational_unit = "system:nodes"
    organization = "system:nodes"
  }
}


resource "kubernetes_certificate_signing_request_v1" "webhook" {
  depends_on = [minikube_cluster.snowblink]

  metadata {
    name = "mutatingwebhook.kube-system"
  }
  spec {
    signer_name = "kubernetes.io/kubelet-serving"
    request = tls_cert_request.webhook.cert_request_pem
    usages = ["digital signature", "key encipherment", "server auth"]
  }

  auto_approve = true
}


data "kubernetes_config_map_v1" "extension-apiserver-authentication" {
  depends_on = [minikube_cluster.snowblink]

  metadata {
    name = "extension-apiserver-authentication"
    namespace = "kube-system"
  }
  immutable = true
}


resource "kubernetes_secret_v1" "webhook" {
  metadata {
    name = "webhook"
    namespace = "kube-system"
  }

  data = {
    "tls.crt" = kubernetes_certificate_signing_request_v1.webhook.certificate
    "tls.key" = tls_private_key.webhook.private_key_pem
  }

  type = "kubernetes.io/tls"
}


resource "kubernetes_deployment_v1" "mutatingwebhook" {
  metadata {
    name = "mutatingwebhook"
    namespace = "kube-system"
  }
  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "mutatingwebhook"
      }
    }

    template {
      metadata {
        annotations = {
          "instrumentation.opentelemetry.io/inject-python" = "opentelemetry/instrumentation"
        }
        labels = {
          app = "mutatingwebhook"
        }
      }
      spec {
        container {
          name = "webhook"
          image = "erikperkins/mutatingwebhook:latest"
          image_pull_policy = "Always"
          env {
            name = "TLS_CERT_FILE"
            value = "certs/tls.crt"
          }
          env {
            name = "TLS_KEY_FILE"
            value = "certs/tls.key"
          }
          port {
            container_port = 8000
          }
          volume_mount {
            name = "webhook"
            mount_path = "/opt/app/certs"
            read_only = true
          }
        }
        volume {
          name = "webhook"
          secret {
            secret_name = kubernetes_secret_v1.webhook.metadata.0.name
          }
        }
      }
    }
  }
}


resource "kubernetes_service_v1" "mutatingwebhook" {
  metadata {
    name = "mutatingwebhook"
    namespace = "kube-system"
  }
  spec {
    selector = {
      app = kubernetes_deployment_v1.mutatingwebhook.spec.0.selector.0.match_labels.app
    }
    port {
      protocol = "TCP"
      port = 8000
      target_port = 8000
    }
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "application" {
  metadata {
    name = "application"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/application/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = ["argoproj.io"]
      api_versions = ["v1alpha1"]
      resources = ["applications"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_expressions {
        key = "application"
        operator = "In"
        values = ["apps", "cert-manager", "jupyterhub"]
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "traefik-gateway" {
  metadata {
    name = "traefik-gateway"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/gateway/traefik/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = ["gateway.networking.k8s.io"]
      api_versions = ["v1"]
      resources = ["gateways"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_labels = {
        "app.kubernetes.io/name" = "traefik"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "prefect-server-pod" {
  metadata {
    name = "prefect-server-pod"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/pod/prefect-server/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = [""]
      api_versions = ["v1"]
      resources = ["pods"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_labels = {
        "app.kubernetes.io/component" = "server"
        "app.kubernetes.io/instance" = "prefect"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "jupyterhub-oauth-secret" {
  metadata {
    name = "jupyterhub-oauth-secret"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/externalsecret/oauth/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = ["external-secrets.io"]
      api_versions = ["v1"]
      resources = ["externalsecrets"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_labels = {
        "app" = "jupyterhub"
        "component" = "hub"
        "externalsecret" = "oauth"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "jupyterhub-singleuser-secret" {
  metadata {
    name = "jupyterhub-singleuser-secret"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/secret/singleuser/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = [""]
      api_versions = ["v1"]
      resources = ["secrets"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_labels = {
        "app.kubernetes.io/name" = "jupyterhub"
        "app.kubernetes.io/component" = "singleuser"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "vllm-model-pod" {
  metadata {
    name = "vllm-model-pod"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/pod/vllm/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = [""]
      api_versions = ["v1"]
      resources = ["pods"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_expressions {
        key = "helm-release-name"
        operator = "In"
        values = ["vllm"]
      }
      match_expressions {
        key = "model"
        operator = "Exists"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "vllm-router-pod" {
  metadata {
    name = "vllm-router-pod"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/pod/vllmrouter/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = [""]
      api_versions = ["v1"]
      resources = ["pods"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    object_selector {
      match_labels = {
        environment = "router"
        release = "router"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}


resource "kubernetes_mutating_webhook_configuration_v1" "kserve-httproute" {
  metadata {
    name = "kserve-httproute"
  }

  webhook {
    name = "mutatingwebhook.kube-system.svc"
    client_config {
      ca_bundle = data.kubernetes_config_map_v1.extension-apiserver-authentication.data.client-ca-file
      service {
        name = kubernetes_service_v1.mutatingwebhook.metadata.0.name
        namespace = "kube-system"
        path = "/httproute/kserve/mutate"
        port = 8000
      }
    }
    rule {
      operations = ["CREATE", "UPDATE"]
      api_groups = ["gateway.networking.k8s.io"]
      api_versions = ["v1"]
      resources = ["httproutes"]
      scope = "Namespaced"
    }
    admission_review_versions = ["v1"]
    namespace_selector {
      match_labels = {
        "kubernetes.io/metadata.name" = "kserve"
      }
    }
    side_effects = "None"
    failure_policy = "Fail"
    match_policy = "Equivalent"
    reinvocation_policy = "Never"
    timeout_seconds = 3
  }
}
