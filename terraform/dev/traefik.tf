resource "kubernetes_namespace_v1" "traefik" {
  depends_on = [minikube_cluster.snowblink]

  metadata {
    name = "traefik"
  }

  timeouts {
    delete = "30m"
  }
}


resource "kubernetes_service_v1" "traefik" {
  wait_for_load_balancer = true

  metadata {
    name      = "traefik"
    namespace = kubernetes_namespace_v1.traefik.id
    labels = {
      "app.kubernetes.io/instance" = "traefik-traefik"
      "app.kubernetes.io/name"     = "traefik"
      "serving.kserve.io/gateway" = "traefik-gateway"
    }
  }

  spec {
    selector = {
      "app.kubernetes.io/instance" = "traefik-traefik"
      "app.kubernetes.io/name"     = "traefik"
    }

    type                              = "LoadBalancer"
    allocate_load_balancer_node_ports = true
    external_traffic_policy           = "Cluster"
    internal_traffic_policy           = "Cluster"
    ip_families                       = ["IPv4"]
    ip_family_policy                  = "SingleStack"

    port {
      name        = "web"
      node_port   = 30000
      port        = 80
      protocol    = "TCP"
      target_port = "web"
    }

    port {
      name        = "websecure"
      node_port   = 30001
      port        = 443
      protocol    = "TCP"
      target_port = "websecure"
    }
  }
}