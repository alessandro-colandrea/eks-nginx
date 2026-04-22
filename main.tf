provider "aws" {
  region = "eu-west-1" # Sostituisci con la tua regione preferita
}

# Richiamo il modulo Network
module "network" {
  source = "./modules/network"
}

# Richiamo il modulo IAM
module "iam" {
  source = "./modules/iam"
}

# Richiamo il modulo ECR
module "ecr" {
  source = "./modules/ecr"
}

# Richiamo il modulo EKS e passo i dati da network e iam
module "eks" {
  source             = "./modules/eks"
  cluster_role_arn   = module.iam.cluster_role_arn
  node_role_arn      = module.iam.node_role_arn
  private_subnet_ids = module.network.private_subnet_ids
  
  # Passiamo una dipendenza fittizia per assicurarci che IAM sia pronto
  cluster_policy_attachment = module.iam.cluster_role_arn 
}
