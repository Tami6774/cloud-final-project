output "config_file_path" {
  description = "Path to the generated service configuration file"
  value       = local_file.service_manifest.filename
}

output "service_summary" {
  description = "Summary of the configured service parameters"
  value       = "${var.app_name} (${var.environment}) on port ${var.app_port} with ${var.replicas} replicas"
}
