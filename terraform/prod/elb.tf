resource "kubernetes_namespace_v1" "traefik" {
  depends_on = [aws_eks_cluster.snowblink]

  metadata {
    name = "traefik"
  }

  timeouts {
    delete = "30m"
  }

  provisioner "local-exec" {
    when = destroy
    command = "kubectl delete APIServices v1beta1.metrics.k8s.io"
  }

  provisioner "local-exec" {
    when = destroy
    command = "kubectl delete APIServices v1beta1.custom.metrics.k8s.io"
  }
}


resource "kubernetes_service_v1" "traefik" {
  wait_for_load_balancer = true

  metadata {
    name      = "traefik"
    namespace = kubernetes_namespace_v1.traefik.id
    annotations = {
      "service.beta.kubernetes.io/aws-load-balancer-name"   = "traefik"
      "service.beta.kubernetes.io/aws-load-balancer-type"   = "nlb"
      "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
    }
    labels = {
      "app.kubernetes.io/instance" = "traefik-traefik"
      "app.kubernetes.io/name"     = "traefik"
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


data "aws_lb" "traefik" {
  depends_on = [kubernetes_service_v1.traefik]
  name       = split("-", split(".", kubernetes_service_v1.traefik.status.0.load_balancer.0.ingress.0.hostname).0).0
}