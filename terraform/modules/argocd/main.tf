resource "aws_iam_user" "glint" {
  name = "glint"
}


resource "aws_iam_access_key" "glint" {
  user = aws_iam_user.glint.name
}


data "aws_iam_policy_document" "secretsmanager" {
  statement {
    effect = "Allow"
    actions = ["secretsmanager:GetSecretValue"]
    resources = ["arn:aws:secretsmanager:us-east-1:*:secret:*"]
  }
}


resource "aws_iam_user_policy" "glint-secretsmanager" {
  name   = "glint-secretsmanager"
  user   = aws_iam_user.glint.name
  policy = data.aws_iam_policy_document.secretsmanager.json
}


resource "helm_release" "argocd" {
  depends_on = [aws_iam_user.glint]

  repository = "https://argoproj.github.io/argo-helm"
  chart = "argo-cd"
  version = "9.1.7"
  name = "argocd"
  namespace = "argocd"
  create_namespace = true
  cleanup_on_fail = true
  wait            = false

  values = [yamlencode(yamldecode(file("../../../argocd/values.yaml")))]

  set = [
    {
      name = "configs.repositories.glint.sshPrivateKey"
      value = sensitive(file("~/.ssh/id_ed25519"))
    },
    {
      name  = "extraObjects[0].stringData.awsAccessKeyId"
      value = sensitive(aws_iam_access_key.glint.id)
    },
    {
      name  = "extraObjects[0].stringData.awsSecretAccessKey"
      value = sensitive(aws_iam_access_key.glint.secret)
    }
  ]

  provisioner "local-exec" {
    command = <<-DOC
    curl -sSL -o argocd-cli https://github.com/argoproj/argo-cd/releases/download/${self.metadata.app_version}/argocd-linux-amd64
    install -m 755 argocd-cli ~/.local/bin/argocd
    rm argocd-cli
    DOC
  }

  provisioner "local-exec" {
    command = "kubectl apply -f ../../../argocd/glint.yaml"
  }

  provisioner "local-exec" {
    command = "kubectl apply -f ../../../argocd/apps/apps.yaml"
  }
}
