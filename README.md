# Home Assignment - Cloud Infrastructure


### Key Components:
- **Frontend**: Nginx-based web application
- **Backend**: Java-based API service running on Tomcat
- **Monitoring**: Grafana and Prometheus for metrics visualization
- **Infrastructure**: AWS EKS cluster with ALB ingress controller
- **Automation**: Fully automated deployment using Terraform

## 🏗️ Architecture

```
Internet → ALB (Public Subnet) → EKS Worker Nodes (Private Subnet)
                ↓
         ┌──────────────┐
         │   Frontend   │
         │    (Nginx)   │
         └──────────────┘
                ↓
         ┌──────────────┐
         │   Backend    │
         │   (Tomcat)   │
         └──────────────┘
                ↓
         ┌──────────────┐
         │  Monitoring  │
         │   Grafana    │
         │  Prometheus  │
         └──────────────┘
```



## 🔧 Prerequisites

Before starting, ensure you have the following installed:

- **AWS CLI** (v2.x or later) - [Installation Guide](https://aws.amazon.com/cli/)
- **Terraform** (v1.0 or later) - [Installation Guide](https://www.terraform.io/downloads)
- **Docker** (v20.x or later) - [Installation Guide](https://docs.docker.com/get-docker/)
- **kubectl** (v1.28 or later) - [Installation Guide](https://kubernetes.io/docs/tasks/tools/)
- **Helm** (v3.x or later) - [Installation Guide](https://helm.sh/docs/intro/install/)

### AWS Account Setup
- Ensure you have AWS credentials configured:
```bash
aws configure
```
- Required permissions: EKS, EC2, VPC, IAM, S3 (for Terraform state)

## 🚀 Deployment Guide

### Step 1: Build and Push Docker Images

You have two options for the application images:

#### Option A: Use Pre-built Images
The following images are already available on Docker Hub:
- Frontend: `roish1/frontend-app:latest`
- Backend: `roish1/backend-app:latest`

#### Option B: Build Your Own Images

**Backend Application:**
```bash
# Navigate to backend directory
cd backend/

# Build the Docker image
docker build -t your-dockerhub-username/backend-app:latest .

# Push to Docker Hub
docker login
docker push your-dockerhub-username/backend-app:latest
```

**Frontend Application:**
```bash
# Navigate to frontend directory
cd frontend/

# Build the Docker image
docker build -t your-dockerhub-username/frontend-app:latest .

# Push to Docker Hub
docker push your-dockerhub-username/frontend-app:latest
```

### Step 2: Deploy Infrastructure with Terraform

#### Initialize Terraform Backend (First Time Only)
```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://your-terraform-state-bucket --region eu-north-1

# Navigate to the environment directory
cd terraform/environments/prod
```

#### Deploy the Infrastructure
```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Apply the configuration
terraform apply
```

This will create:
- VPC with 2 public and 2 private subnets
- EKS cluster with 2 worker nodes
- ALB Ingress Controller
- Monitoring stack (Grafana & Prometheus)
- Frontend and Backend applications

**Note:** The complete deployment takes approximately 15-20 minutes.

### Step 3: Configure kubectl Access
```bash
# Update kubeconfig
aws eks update-kubeconfig --region eu-north-1 --name home-assignment-eks-prod

# Verify cluster access
kubectl get nodes
```

## 🌐 Accessing the Applications

After successful deployment, you can access the applications using the following methods:

### Get Access URLs
```bash
# Get all application URLs
terraform output -json

# Get specific URLs
terraform output monitoring_urls
terraform output application_urls
```

### Application Endpoints

#### Frontend Application
- **URL**: The ALB DNS will be displayed in Terraform outputs
- **Example**: `http://k8s-default-frontend-xxxxx.eu-north-1.elb.amazonaws.com`
- **Features**: Simple web interface displaying "Hello from Frontend!"

#### Backend Application
- **URL**: Available through the ALB endpoint
- **Example**: `http://k8s-default-backend-xxxxx.eu-north-1.elb.amazonaws.com`
- **Endpoints**:
  - `/` - Health check endpoint
  - `/api/status` - API status endpoint

#### Grafana Dashboard
- **URL**: `http://k8s-monitoring-xxxxx.eu-north-1.elb.amazonaws.com`
- **Username**: `admin`
- **Password**: 
  ```bash
  terraform output -raw grafana_admin_password
  ```
- **Features**: 
  - Pre-configured Prometheus datasource
  - Kubernetes cluster metrics
  - Node and pod monitoring dashboards

## 📊 Terraform Modules

### VPC Module
- Creates a VPC with CIDR 10.1.0.0/16
- 2 public subnets with Internet Gateway
- 2 private subnets with NAT Gateway
- Security groups for SSH and HTTP/HTTPS access

### EKS Module
- Deploys EKS cluster version 1.32
- Managed node group with 2 t3.medium instances
- OIDC provider for IAM roles
- Essential add-ons (CoreDNS, kube-proxy, VPC CNI)

### ALB Controller Module
- Installs AWS Load Balancer Controller
- Configures IAM roles for service accounts (IRSA)
- Manages ingress resources for external access

### Monitoring Module
- Deploys Prometheus for metrics collection
- Installs Grafana for visualization
- Pre-configured dashboards and datasources
- Exposed via ALB ingress

### Frontend Module
- Deploys Nginx-based frontend application
- Configures service and ingress

### Backend Module
- Deploys Java application on Tomcat
- Configures service and ingress

## 🔧 Configuration

### Environment Variables
Edit `terraform/environments/prod/terraform.tfvars` to customize:

```hcl
# Cluster Configuration
cluster_name         = "home-assignment-eks-prod"
node_instance_type   = "t3.medium"
desired_node_count   = 2

# Application Images
backend_image  = "roish1/backend-app:latest"
frontend_image = "roish1/frontend-app:latest"

# Monitoring
grafana_admin_password = "YourSecurePassword123!"
```

### Cost Optimization
- Use SPOT instances for development: `capacity_type = "SPOT"`
- Reduce node count for testing: `desired_node_count = 1`
- Use single NAT Gateway: Configure in VPC module

## 🧹 Cleanup

To destroy all resources and avoid AWS charges:

```bash
# Navigate to environment directory
cd terraform/environments/prod

# Destroy all resources
terraform destroy

# Confirm by typing 'yes' when prompted
```

### Useful Commands

```bash
# Check cluster status
kubectl get nodes
kubectl get pods --all-namespaces

# View application logs
kubectl logs -l app=frontend
kubectl logs -l app=backend

# Check ingress/ALB status
kubectl get ingress --all-namespaces
kubectl describe ingress <ingress-name>

# Monitor resource usage
kubectl top nodes
kubectl top pods --all-namespaces
```
