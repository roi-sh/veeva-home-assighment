output "deployment_name" {
  description = "The name of the created Deployment"
  value       = try(kubernetes_deployment.deployment.metadata[0].name, "")
}

output "service_name" {
  description = "The name of the created Service"
  value       = try(kubernetes_service.service.metadata[0].name, "")
}

output "service_port" {
  description = "The port number exposed by the Service"
  value       = try(kubernetes_service.service.spec[0].port[0].port, 80)
}

output "ingress_name" {
  description = "The name of the created Ingress (if enabled)"
  value       =  try(kubernetes_ingress_v1.ingress.metadata[0].name, "")
}

output "ingress_url" {
  description = "The external URL of the application through Ingress. Shows 'Pending' while the ALB is provisioning."
  value       =  try(
    kubernetes_ingress_v1.ingress.status[0].load_balancer[0].ingress[0].hostname,
    "Pending"
  )
}

output "service_url" {
  description = "The internal cluster DNS name for accessing the Service"
  value       = try(
    "${kubernetes_service.service.metadata[0].name}.${kubernetes_service.service.metadata[0].namespace}.svc.cluster.local:${kubernetes_service.service.spec[0].port[0].port}",
    "Service information not available"
  )
}

output "application_endpoints" {
  description = "All available endpoints for the application"
  value = {
    internal = try(
      "${kubernetes_service.service.metadata[0].name}.${kubernetes_service.service.metadata[0].namespace}.svc.cluster.local:${kubernetes_service.service.spec[0].port[0].port}",
      "Service information not available"
    )
    external =  try(
      kubernetes_ingress_v1.ingress.status[0].load_balancer[0].ingress[0].hostname,
      "Pending"
    )
  }
}