data "aws_route53_zone" "snowblink" {
  name = "snowb.link"
}


resource "aws_route53_record" "root" {
  zone_id = data.aws_route53_zone.snowblink.zone_id
  name    = "snowb.link"
  type    = "A"

  alias {
    name                   = data.aws_lb.traefik.dns_name
    zone_id                = data.aws_lb.traefik.zone_id
    evaluate_target_health = true
  }
}


resource "aws_route53_record" "all" {
  zone_id = data.aws_route53_zone.snowblink.zone_id
  name    = "*.snowb.link"
  type    = "CNAME"
  ttl     = "30"
  records = [kubernetes_service_v1.traefik.status.0.load_balancer.0.ingress.0.hostname]
}


data "aws_iam_policy_document" "route53_assume_role_policy" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.eks.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:cert-manager:cert-manager-acme-dns01-route53"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}


resource "aws_iam_role" "route53" {
  name               = "cert-manager-acme-dns01-route53"
  assume_role_policy = data.aws_iam_policy_document.route53_assume_role_policy.json
}


data "aws_iam_policy_document" "route53" {
  statement {
    effect = "Allow"
    actions = ["route53:GetChange"]
    resources = ["arn:aws:route53:::change/*"]
  }

  statement {
    effect = "Allow"
    actions = ["route53:ChangeResourceRecordSets", "route53:ListResourceRecordSets"]
    resources = ["arn:aws:route53:::hostedzone/*"]
  }

  statement {
    effect = "Allow"
    actions = ["route53:ListHostedZonesByName"]
    resources = ["*"]
  }
}


resource "aws_iam_policy" "route53" {
  name = "route53"
  policy = data.aws_iam_policy_document.route53.json
}


resource "aws_iam_role_policy_attachment" "dns01" {
  role       = aws_iam_role.route53.name
  policy_arn = aws_iam_policy.route53.arn
}