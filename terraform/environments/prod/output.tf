output "cluster_info" {
  description = "EKS Cluster information"
  value = {
    cluster_name     = module.eks.cluster_name
    cluster_endpoint = module.eks.cluster_endpoint
    cluster_version  = var.cluster_version
    region          = var.region
  }
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "vpc_info" {
  description = "VPC information"
  value = {
    vpc_id          = module.vpc.vpc_id
    vpc_cidr        = var.vpc_cidr
    public_subnets  = module.vpc.public_subnet_ids
    private_subnets = module.vpc.private_subnet_ids
  }
}

output "application_urls" {
  description = "Application access URLs"
  value = {
    frontend = {
      ingress_url = try(module.frontend.ingress_url, "Not configured")
      service_url = try(module.frontend.service_url, "Not configured")
      port        = try(module.frontend.service_port, "80")
    }
    backend = {
      ingress_url = try(module.backend.ingress_url, "Not configured")
      service_url = try(module.backend.service_url, "Not configured")
      port        = try(module.backend.service_port, "80")
    }
  }
}

output "monitoring_urls" {
  description = "Monitoring stack access URLs"
  value = {
    grafana = {
      url      = try(module.monitoring.grafana_url, "Pending...")
      username = "admin"
      password = "Use: terraform output -raw grafana_admin_password"
    }
    alb_dns = try(module.monitoring.alb_dns, "Pending...")
  }
}

output "grafana_admin_password" {
  description = "Grafana admin password (sensitive)"
  value       = var.grafana_admin_password
  sensitive   = true
}

output "load_balancers" {
  description = "Load balancer endpoints"
  value = {
    monitoring_alb = try(module.monitoring.alb_dns, "Not created")
    frontend_alb   = try(module.frontend.ingress_url, "Not created")
    backend_alb    = try(module.backend.ingress_url, "Not created")
  }
}