resource "kubernetes_namespace" "alb_controller" {
  count = var.create_namespace ? 1 : 0

  metadata {
    name = var.namespace
    labels = {
      name        = var.namespace
      environment = var.environment
    }
  }
}

resource "kubernetes_service_account" "alb_controller" {
  metadata {
    name      = var.service_account_name
    namespace = var.namespace

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.alb_controller.arn
    }

    labels = {
      "app.kubernetes.io/name"       = "aws-load-balancer-controller"
      "app.kubernetes.io/component"  = "controller"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  depends_on = [
    kubernetes_namespace.alb_controller
  ]
}

resource "helm_release" "alb_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = var.chart_version
  namespace  = var.namespace

  values = [
    yamlencode({
      clusterName = var.cluster_name

      serviceAccount = {
        create = false
        name   = var.service_account_name
      }

      replicaCount = var.replicas

      vpcId = var.vpc_id

      region = var.region

      resources = {
        limits = {
          cpu    = "200m"
          memory = "500Mi"
        }
        requests = {
          cpu    = "100m"
          memory = "200Mi"
        }
      }

      nodeSelector = {
        "kubernetes.io/os" = "linux"
      }

      securityContext = {
        fsGroup = 65534
      }

      enableCertManager = false

      logLevel = "info"

      defaultTags = {
        Environment = var.environment
        ManagedBy   = "aws-load-balancer-controller"
      }
    })
  ]

  depends_on = [
    aws_iam_role_policy_attachment.alb_controller,
    kubernetes_service_account.alb_controller
  ]
}

resource "kubernetes_ingress_class_v1" "alb" {
  count = var.create_ingress_class ? 1 : 0
  metadata {
    name = "alb"

    annotations = {
      "ingressclass.kubernetes.io/is-default-class" = "true"
    }

    labels = {
      "app.kubernetes.io/name"       = "aws-load-balancer-controller"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  spec {
    controller = "ingress.k8s.aws/alb"
  }

  depends_on = [helm_release.alb_controller]
}