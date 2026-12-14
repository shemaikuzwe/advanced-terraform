
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.name
  kubernetes_version = "1.33"

  # Optional
  endpoint_public_access = true

  # Optional: Adds the current caller identity as an administrator via cluster access entry
  enable_cluster_creator_admin_permissions = true

  # Enables EKS Auto mode
  compute_config = {
    enabled    = true
    node_pools = ["general-purpose"]
  }
  # localstack only
  # eks_managed_node_groups = {
  #   default = {
  #     min_size       = 1
  #     max_size       = 2
  #     desired_size   = 1
  #     instance_types = ["t3.medium"]
  #   }
  # }
  additional_security_group_ids = var.security_group_ids

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnets
  access_entries = {
    deploy = {
      principal_arn = var.deploy_role_arn
      policy_associations = {
        edit = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
          access_scope = {
            type       = "namespace"
            namespaces = ["app"]
          }
      } }
    }
  }
}
