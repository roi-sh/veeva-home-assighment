variable "region" {
  description = "AWS region for resources"
  type        = string
  default     = "eu-north-1"
}

variable "environment" {
  description = "Environment name (dev/staging/prod)"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
  default     = "home-assignment"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
}

variable "private_subnets" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

variable "enable_ssh" {
  description = "Enable SSH access to instances"
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.32"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.medium"
}

variable "desired_node_count" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_node_count" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "max_node_count" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 2
}

variable "capacity_type" {
  description = "Capacity type for nodes (ON_DEMAND or SPOT)"
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "Capacity type must be ON_DEMAND or SPOT."
  }
}

variable "enable_public_access" {
  description = "Enable public API endpoint access for EKS cluster"
  type        = bool
  default     = true
}

variable "monitoring_namespace" {
  description = "Kubernetes namespace for monitoring stack"
  type        = string
  default     = "monitoring"
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana"
  type        = string
  sensitive   = true
  default     = "ChangeMe123!"
}

variable "app_namespace" {
  description = "Kubernetes namespace for applications"
  type        = string
  default     = "default"
}

variable "backend_app_name" {
  description = "Name of the backend application"
  type        = string
  default     = "backend"
}

variable "backend_image" {
  description = "Docker image for backend application"
  type        = string
  default     = "roish1/backend-app:latest"
}

variable "backend_replicas" {
  description = "Number of backend replicas"
  type        = number
  default     = 2
}

variable "backend_resources" {
  description = "Resource limits and requests for backend"
  type = object({
    cpu_limit      = string
    memory_limit   = string
    cpu_request    = string
    memory_request = string
  })
  default = {
    cpu_limit      = "500m"
    memory_limit   = "512Mi"
    cpu_request    = "250m"
    memory_request = "256Mi"
  }
}

variable "frontend_app_name" {
  description = "Name of the frontend application"
  type        = string
  default     = "frontend"
}

variable "frontend_image" {
  description = "Docker image for frontend application"
  type        = string
  default     = "roish1/frontend-app:latest"
}

variable "frontend_replicas" {
  description = "Number of frontend replicas"
  type        = number
  default     = 2
}

variable "frontend_resources" {
  description = "Resource limits and requests for frontend"
  type = object({
    cpu_limit      = string
    memory_limit   = string
    cpu_request    = string
    memory_request = string
  })
  default = {
    cpu_limit      = "500m"
    memory_limit   = "512Mi"
    cpu_request    = "250m"
    memory_request = "256Mi"
  }
}