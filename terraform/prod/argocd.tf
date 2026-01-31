resource "aws_iam_user" "snowblink" {
  name = "snowblink"
}


resource "aws_iam_access_key" "snowblink" {
  user = aws_iam_user.snowblink.name
}


data "aws_iam_policy_document" "secretsmanager" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
    ]
    resources = ["arn:aws:secretsmanager:us-east-1:*:*"]
  }
}


data "aws_iam_policy_document" "s3" {
  statement {
    effect    = "Allow"
    actions   = ["s3:*", "s3-object-lambda:*"]
    resources = ["arn:aws:s3:::minikube-jupyterhub-data", "arn:aws:s3:::minikube-jupyterhub-data/*"]
  }
}


resource "aws_iam_user_policy" "snowblink-secretsmanager" {
  name   = "snowblink-secretsmanager"
  user   = aws_iam_user.snowblink.name
  policy = data.aws_iam_policy_document.secretsmanager.json
}


resource "aws_iam_user_policy" "snowblink-s3" {
  name   = "snowblink"
  user   = aws_iam_user.snowblink.name
  policy = data.aws_iam_policy_document.s3.json
}


data "aws_secretsmanager_secret" "argocd-admin" {
  name = "snowblink/argocd/admin"
}


data "aws_secretsmanager_secret_version" "argocd-admin" {
  secret_id = data.aws_secretsmanager_secret.argocd-admin.id
}


resource "helm_release" "argocd" {
  depends_on = [aws_eks_addon.ebs_csi_driver, kubernetes_service_v1.traefik]

  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "9.3.4"
  name             = "argocd"
  namespace        = "argocd"
  cleanup_on_fail  = true
  create_namespace = true
  wait             = false

  values = [yamlencode({
    crds = {
      keep = false
    }
    global = {
      image = {
        tag = "v3.3.0-rc1"
      }
      domain = "argocd.snowb.link"
    }
    controller = {
      resources = {
        requests = {
          cpu = "250m"
          memory = "512Mi"
        }
        limits = {
          cpu = "500m"
          memory = "1Gi"
        }
      }
    }
    server = {
      certificate = {
        enabled = false
      }
      ingress = {
        enabled = false
      }
      extraArgs = ["--insecure"]
    }
    configs = {
      cm = {
        "exec.enabled" = true
        "statusbadge.enabled" = true
        "resource.customizations" = <<-LUA
          argoproj.io/Application:
            health.lua: |
              hs = {}
              hs.status = "Progressing"
              hs.message = ""
              if obj.status ~= nil then
                if obj.status.health ~= nil then
                  hs.status = obj.status.health.status
                  if obj.status.health.message ~= nil then
                    hs.message = obj.status.health.message
                  end
                end
              end
              return hs
          LUA
      }
      params = {
        "controller.sync.wave.delay.seconds" = 2
      }
      repositories = {
        snowblink = {
          name = "snowblink"
          type = "git"
          url = "git@github.com:erikperkins/snowblink"
          project = "snowblink"
          sshPrivateKey = sensitive(file("~/.ssh/id_ed25519"))
        }
      }
      secret = {
        argocdServerAdminPassword = sensitive(jsondecode(data.aws_secretsmanager_secret_version.argocd-admin.secret_string)["password"])
        argocdServerAdminPasswordMtime = sensitive(jsondecode(data.aws_secretsmanager_secret_version.argocd-admin.secret_string)["mtime"])
      }
    }
    extraObjects = [
      {
        apiVersion = "v1"
        kind = "Secret"
        metadata = {
          name = "aws"
          annotations = {
            "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true"
            "reflector.v1.k8s.emberstack.com/reflection-auto-enabled" = "true"
            "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "jupyterhub"
            "relfector.v1.k8s.emberstack.com/reflection-auto-namespaces" = "jupyterhub"
          }
        }
        stringData = {
          awsAccessKeyId = sensitive(aws_iam_access_key.snowblink.id)
          awsSecretAccessKey = sensitive(aws_iam_access_key.snowblink.secret)
        }
      }
    ]
  })]
}


resource "helm_release" "argocd-apps" {
  depends_on = [helm_release.argocd]

  repository = "https://argoproj.github.io/argo-helm"
  chart = "argocd-apps"
  version = "2.0.4"
  name = "argocd-apps"
  namespace = "argocd"
  create_namespace = true
  cleanup_on_fail = true
  wait            = false

  values = [yamlencode({
    projects = {
      snowblink = {
        finalizers = ["resources-finalizer.argocd.argoproj.io"]
        namespace = "argocd"
        sourceRepos = ["*"]
        destinations = [{
          name = "in-cluster"
          namespace = "*"
        }]
        clusterResourceWhitelist = [{
          group = "*"
          kind = "*"
        }]
      }
    },
    applications = {
      apps = {
        finalizers = ["resources-finalizer.argocd.argoproj.io"]
        project = "snowblink"
        source = {
          repoURL = "git@github.com:erikperkins/snowblink"
          path = "argocd/apps"
          targetRevision = "HEAD"
          directory = {
            include = "base/apps.yaml"
            recurse = true
          }
        }
        destination = {
          name = "in-cluster"
          namespace = "argocd"
        }
        syncPolicy = {
          automated = {
            enabled = true
            selfHeal = true
            prune = true
          }
          syncOptions = ["CreateNamespace=true", "ApplyOutOfSyncOnly=true"]
        }
      }
    }
  })]
}
