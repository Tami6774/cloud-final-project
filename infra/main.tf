terraform {
  required_version = ">= 1.5.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "service_manifest" {
  filename = "${path.module}/generated/service-config.json"
  content = jsonencode({
    app_name    = var.app_name
    environment = var.environment
    replicas    = var.replicas
    port        = var.app_port
  })
}
