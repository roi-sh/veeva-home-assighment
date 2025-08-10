output "alb_controller_role_arn" {
  description = "IAM role ARN for ALB Controller"
  value       = aws_iam_role.alb_controller.arn
}

output "alb_controller_service_account" {
  description = "Service account name for ALB Controller"
  value       = kubernetes_service_account.alb_controller.metadata[0].name
}

output "alb_controller_namespace" {
  description = "Namespace where ALB Controller is deployed"
  value       = var.namespace
}

output "ingress_class_name" {
  description = "Name of the IngressClass for ALB"
  value       = try(kubernetes_ingress_class_v1.alb[0].metadata[0].name, "alb")
}

output "status" {
  description = "ALB Controller deployment status"
  value       = helm_release.alb_controller.status
}