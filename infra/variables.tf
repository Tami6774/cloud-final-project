variable "app_name" {
  description = "Name of the cloud demo application"
  type        = string
  default     = "cloud-demo"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "staging"
}

variable "replicas" {
  description = "Number of application replicas"
  type        = number
  default     = 2
}

variable "app_port" {
  description = "Container HTTP port"
  type        = number
  default     = 8000
}
