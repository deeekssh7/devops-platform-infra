resource "helm_release" "prometheus_grafana" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true
  version          = "61.1.0"

  values = [
    <<-EOT
    grafana:
      service:
        type: LoadBalancer
      adminPassword: "admin123"
    prometheus:
      prometheusSpec:
        retention: 7d
    EOT
  ]
}