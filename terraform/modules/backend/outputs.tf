output "deployment_name" {
  description = "Name of the created Deployment"
  value       = try(kubernetes_deployment.deployment.metadata[0].name, "")
}

output "service_name" {
  description = "Name of the created Service"
  value       = try(kubernetes_service.service.metadata[0].name, "")
}

output "service_port" {
  description = "Port number exposed by the Service"
  value       = try(kubernetes_service.service.spec[0].port[0].port, 80)
}

output "ingress_url" {
  description = "External URL of the LoadBalancer Service (may show 'pending' while provisioning)"
  value       = try(
    "http://${kubernetes_service.service.status[0].load_balancer[0].ingress[0].hostname}",
    "LoadBalancer is pending"
  )
}

output "service_url" {
  description = "Internal cluster DNS endpoint for the Service"
  value       = try(
    "${kubernetes_service.service.metadata[0].name}.${kubernetes_service.service.metadata[0].namespace}.svc.cluster.local:${kubernetes_service.service.spec[0].port[0].target_port}",
    "Service information not available"
  )
}