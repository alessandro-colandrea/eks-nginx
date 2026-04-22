variable "cluster_role_arn" {}
variable "node_role_arn" {}
variable "private_subnet_ids" { type = list(string) }
variable "cluster_policy_attachment" {} # Serve per il depends_on
