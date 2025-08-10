data "aws_eks_cluster_auth" "cluster" {
  name = module.eks.cluster_name
}


module "vpc" {
  source = "../../modules/vpc"

  region       = var.region
  cluster_name = var.cluster_name
  environment  = var.environment
  project_name = var.project_name

  cidr_block     = var.vpc_cidr
  public_subnet  = var.public_subnets
  private_subnet = var.private_subnets
  azs            = var.availability_zones

  enable_ssh = var.enable_ssh
}

module "eks" {
  source = "../../modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version  # Use variable instead of hardcoded
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnet_ids

  node_instance_type   = var.node_instance_type
  capacity_type        = var.capacity_type
  desired_node_count   = var.desired_node_count
  min_node_count       = var.min_node_count
  max_node_count       = var.max_node_count
  enable_public_access = var.enable_public_access

  environment = var.environment

  depends_on = [module.vpc]
}

module "alb_controller" {
  source = "../../modules/alb-controller"

  providers = {
    kubernetes = kubernetes.eks
    helm       = helm.eks
  }

  cluster_name                       = module.eks.cluster_name
  oidc_provider_arn                  = module.eks.oidc_provider_arn
  oidc_provider_url                  = module.eks.oidc_provider_url
  vpc_id                            = module.vpc.vpc_id
  region                            = var.region
  environment                       = var.environment

  depends_on = [module.eks]
}

module "monitoring" {
  source = "../../modules/monitoring"

  providers = {
    kubernetes = kubernetes.eks
    helm       = helm.eks
  }

  namespace              = var.monitoring_namespace
  environment            = var.environment
  grafana_admin_password = var.grafana_admin_password

  depends_on = [
    module.eks,
    module.alb_controller
  ]
}

module "backend" {
  source = "../../modules/backend"

  providers = {
    kubernetes = kubernetes.eks
  }

  app_name        = var.backend_app_name
  namespace       = var.app_namespace
  container_image = var.backend_image
  replicas        = var.backend_replicas

  cpu_limit      = var.backend_resources.cpu_limit
  memory_limit   = var.backend_resources.memory_limit
  cpu_request    = var.backend_resources.cpu_request
  memory_request = var.backend_resources.memory_request

  depends_on = [
    module.eks,
    module.alb_controller
  ]
}

module "frontend" {
  source = "../../modules/frontend"

  providers = {
    kubernetes = kubernetes.eks
  }

  app_name        = var.frontend_app_name
  namespace       = var.app_namespace
  container_image = var.frontend_image
  replicas        = var.frontend_replicas

  cpu_limit      = var.frontend_resources.cpu_limit
  memory_limit   = var.frontend_resources.memory_limit
  cpu_request    = var.frontend_resources.cpu_request
  memory_request = var.frontend_resources.memory_request

  depends_on = [
    module.eks,
    module.alb_controller
  ]
}