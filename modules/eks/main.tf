# 1. Il Cluster Control Plane (Il "Cervello")
resource "aws_eks_cluster" "this" {
  name     = "my-eks-cluster"
  role_arn = var.cluster_role_arn # ARN creato nel modulo IAM

  vpc_config {
    subnet_ids = var.private_subnet_ids # I nodi staranno qui
    endpoint_private_access = true      # Permette ai nodi di parlare col cluster internamente
    endpoint_public_access  = true      # Ti permette di usare kubectl dal tuo PC
  }
}

# 2. Managed Node Group (I "Muscoli")
resource "aws_eks_node_group" "general" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "worker-nodes"
  node_role_arn   = var.node_role_arn # ARN creato nel modulo IAM
  subnet_ids      = var.private_subnet_ids

  scaling_config {
    desired_size = 2 # Numero di nodi attivi
    max_size     = 3
    min_size     = 1
  }

  instance_types = ["t3.small"] # t3.medium è il minimo consigliato per EKS

  # Assicura che i ruoli IAM siano pronti prima di creare i nodi
  depends_on = [
    var.cluster_policy_attachment
  ]
}

# 3. OIDC Provider
# Serve per IRSA: permette a K8s di autenticare i pod verso AWS IAM
data "tls_certificate" "eks" {
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "oidc" {
  client_id_list  = ["://amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer
}
