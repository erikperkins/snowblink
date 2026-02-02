resource "aws_eks_cluster" "snowblink" {
  depends_on = [aws_iam_role_policy_attachment.snowblink-AmazonEKSClusterPolicy]

  name     = "snowblink"
  role_arn = aws_iam_role.eks.arn

  vpc_config {
    subnet_ids = [
      aws_subnet.public_1.id,
      aws_subnet.public_2.id,
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]
  }

  provisioner "local-exec" {
    command = "aws eks --region us-east-1 update-kubeconfig --name snowblink --profile terraform"
  }
}


resource "aws_eks_node_group" "private-nodes" {
  depends_on = [
    aws_iam_role_policy_attachment.nodes-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.nodes-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.nodes-AmazonEC2ContainerRegistryReadOnly
  ]

  cluster_name    = aws_eks_cluster.snowblink.name
  node_group_name = "nodes"
  node_role_arn   = aws_iam_role.nodes.arn
  disk_size       = 80

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  capacity_type  = "SPOT"
  instance_types = ["t3.large"]

  scaling_config {
    desired_size = 4
    max_size     = 8
    min_size     = 1
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  labels = {
    type = "plain"
  }
}


resource "aws_eks_node_group" "private-gpu-nodes" {
  depends_on = [
    aws_iam_role_policy_attachment.nodes-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.nodes-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.nodes-AmazonEC2ContainerRegistryReadOnly
  ]

  cluster_name    = aws_eks_cluster.snowblink.name
  node_group_name = "gpu-nodes"
  node_role_arn   = aws_iam_role.nodes.arn
  ami_type        = "AL2023_x86_64_NVIDIA"
  disk_size       = 80

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  capacity_type  = "SPOT"
  instance_types = ["g4dn.xlarge"]

  scaling_config {
    desired_size = 3
    max_size     = 6
    min_size     = 3
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  taint {
    key    = "compute"
    value  = "gpu"
    effect = "NO_SCHEDULE"
  }

  labels = {
    type = "gpu"
  }
}


resource "aws_eks_node_group" "jupyter-nodes" {
  depends_on = [
    aws_iam_role_policy_attachment.nodes-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.nodes-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.nodes-AmazonEC2ContainerRegistryReadOnly
  ]

  cluster_name    = aws_eks_cluster.snowblink.name
  node_group_name = "jupyter"
  node_role_arn   = aws_iam_role.nodes.arn
  disk_size       = 40

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  capacity_type  = "SPOT"
  instance_types = ["t3.medium"]

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  taint {
    key    = "hub.jupyter.org/dedicated"
    value  = "user"
    effect = "NO_SCHEDULE"
  }

  labels = {
    type = "jupyter"
    "hub.jupyter.org/node-purpose" = "user"
  }
}


data "tls_certificate" "eks" {
  url = aws_eks_cluster.snowblink.identity[0].oidc[0].issuer
}


resource "aws_eks_addon" "ebs_csi_driver" {
  depends_on = [aws_eks_cluster.snowblink]

  cluster_name             = aws_eks_cluster.snowblink.name
  addon_name               = "aws-ebs-csi-driver"
  addon_version            = "v1.54.0-eksbuild.1"
  service_account_role_arn = aws_iam_role.ebs_csi_driver.arn
  configuration_values = jsonencode({
    defaultStorageClass = {
      enabled = true
    }
  })
}