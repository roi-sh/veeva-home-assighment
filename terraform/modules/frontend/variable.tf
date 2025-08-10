variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "frontend"
}

variable "namespace" {
  description = "The Kubernetes namespace to deploy resources into"
  type        = string
  default     = "default"
}

variable "container_image" {
  description = "Container image to deploy"
  type        = string
  default     = "roish1/frontend-app:latest"
}

variable "replicas" {
  description = "Number of replicas"
  type        = number
  default     = 1
}

variable "cpu_limit" {
  description = "CPU limit"
  type        = string
  default     = "200m"
}

variable "memory_limit" {
  description = "Memory limit"
  type        = string
  default     = "256Mi"
}

variable "cpu_request" {
  description = "CPU request"
  type        = string
  default     = "100m"
}

variable "memory_request" {
  description = "Memory request"
  type        = string
  default     = "128Mi"
}