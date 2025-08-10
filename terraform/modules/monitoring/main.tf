resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = var.namespace

    labels = {
      name = var.namespace
    }
  }
}

resource "time_sleep" "wait_for_namespace" {
  depends_on = [kubernetes_namespace.monitoring]
  create_duration = "10s"
}

resource "helm_release" "prometheus" {
  count      = var.enable_prometheus ? 1 : 0
  name       = "prometheus"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  version    = var.prometheus_chart_version
  timeout    = 600
  wait       = true

  set {
    name  = "server.persistentVolume.enabled"
    value = var.prometheus_storage_size != "" ? "true" : "false"
  }

  set {
    name  = "server.persistentVolume.size"
    value = var.prometheus_storage_size
  }

  set {
    name  = "server.retention"
    value = var.prometheus_retention
  }

  set {
    name  = "alertmanager.enabled"
    value = "false"
  }

  set {
    name  = "pushgateway.enabled"
    value = "false"
  }

  set {
    name  = "nodeExporter.enabled"
    value = "true"
  }

  set {
    name  = "server.service.type"
    value = var.prometheus_service_type
  }

  set {
    name  = "server.service.port"
    value = "80"
  }

  set {
    name  = "server.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "server.resources.requests.cpu"
    value = "100m"
  }

  depends_on = [time_sleep.wait_for_namespace]
}

resource "helm_release" "grafana" {
  count      = var.enable_grafana ? 1 : 0
  name       = "grafana"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  repository = "https://grafana.github.io/helm-charts"
  chart      = "grafana"
  version    = var.grafana_chart_version
  timeout    = 600
  wait       = true

  set {
    name  = "persistence.enabled"
    value = var.grafana_storage_size != "" ? "true" : "false"
  }

  set {
    name  = "persistence.size"
    value = var.grafana_storage_size
  }

  set {
    name  = "service.type"
    value = "ClusterIP"  # Keep as ClusterIP since we're using ingress
  }

  set {
    name  = "service.port"
    value = "80"
  }

  set_sensitive {
    name  = "adminPassword"
    value = var.grafana_admin_password
  }

  # Configure Prometheus datasource only if Prometheus is enabled
  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.apiVersion"
      value = "1"
    }
  }

  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.datasources[0].name"
      value = "Prometheus"
    }
  }

  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.datasources[0].type"
      value = "prometheus"
    }
  }

  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.datasources[0].url"
      value = "http://prometheus-server.${var.namespace}.svc.cluster.local"
    }
  }

  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.datasources[0].access"
      value = "proxy"
    }
  }

  dynamic "set" {
    for_each = var.enable_prometheus ? [1] : []
    content {
      name  = "datasources.datasources\\.yaml.datasources[0].isDefault"
      value = "true"
    }
  }

  set {
    name  = "resources.requests.memory"
    value = "128Mi"
  }

  set {
    name  = "resources.requests.cpu"
    value = "100m"
  }

  depends_on = [
    time_sleep.wait_for_namespace,
    helm_release.prometheus
  ]
}

resource "time_sleep" "wait_for_deployments" {
  depends_on = [
    helm_release.prometheus,
    helm_release.grafana
  ]
  create_duration = "30s"
}