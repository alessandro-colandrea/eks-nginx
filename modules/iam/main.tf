# 1. RUOLO PER IL CLUSTER (Control Plane)
# Questo permette ad AWS EKS di gestire risorse per tuo conto (es. creare Load Balancers)
resource "aws_iam_role" "cluster" {
  name = "eks-cluster-role"

  # Trust Policy: dice che solo il servizio EKS può assumere questo ruolo
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

# Policy standard di AWS per il Control Plane
resource "aws_iam_role_policy_attachment" "cluster_AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.cluster.name
}

# 2. RUOLO PER I NODI (Worker Nodes)
# Questo permette alle istanze EC2 di collegarsi al cluster e scaricare immagini
resource "aws_iam_role" "nodes" {
  name = "eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# Policy per far sì che il nodo possa parlare con il Cluster
resource "aws_iam_role_policy_attachment" "node_AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.nodes.name
}

# Policy per il networking (CNI plugin) - permette ai pod di avere un IP nella VPC
resource "aws_iam_role_policy_attachment" "node_AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.nodes.name
}

# Policy fondamentale per il tuo progetto: permette di scaricare immagini da ECR
resource "aws_iam_role_policy_attachment" "node_AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.nodes.name
}
