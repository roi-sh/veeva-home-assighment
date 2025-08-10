output "namespace" {
  description = "Monitoring namespace"
  value       = kubernetes_namespace.monitoring.metadata[0].name
}

output "grafana_url" {
  description = "Grafana external URL"
  value = try(
    "http://${kubernetes_ingress_v1.monitoring.status[0].load_balancer[0].ingress[0].hostname}",
    "ALB provisioning..."
  )
}

output "alb_dns" {
  description = "ALB DNS name"
  value = try(
    kubernetes_ingress_v1.monitoring.status[0].load_balancer[0].ingress[0].hostname,
    "Pending"
  )
}

output "grafana_admin_password" {
  description = "Grafana admin password"
  value       = var.grafana_admin_password
  sensitive   = true
}