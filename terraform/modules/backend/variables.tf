variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "backend"
}

variable "namespace" {
  description = "The Kubernetes namespace to deploy resources into"
  type        = string
  default     = "default"
}

variable "container_image" {
  description = "Container image to deploy"
  type        = string
  default     = "roish1/backend-app:latest"
}

variable "replicas" {
  description = "Number of replicas"
  type        = number
  default     = 1
}

variable "cpu_limit" {
  description = "CPU limit"
  type        = string
  default     = "500m"
}

variable "memory_limit" {
  description = "Memory limit"
  type        = string
  default     = "512Mi"
}

variable "cpu_request" {
  description = "CPU request"
  type        = string
  default     = "250m"
}

variable "memory_request" {
  description = "Memory request"
  type        = string
  default     = "256Mi"
}