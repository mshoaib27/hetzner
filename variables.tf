variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "network_cidr" {
  description = "CIDR block for the network"
  type        = string
  default     = "10.0.0.0/8"
}

variable "server_count" {
  description = "Number of servers to create"
  type        = number
  default     = 3
}

variable "server_type" {
  description = "Hetzner server type"
  type        = string
  default     = "cx22"
}

variable "server_image" {
  description = "Server OS image"
  type        = string
  default     = "ubuntu-22.04"
}

variable "volume_count" {
  description = "Number of volumes to create"
  type        = number
  default     = 2
}

variable "volume_size" {
  description = "Size of volumes in GB"
  type        = number
  default     = 50
}

variable "lb_algorithm" {
  description = "Load balancer algorithm"
  type        = string
  default     = "round_robin"
}

variable "lb_port" {
  description = "Load balancer port"
  type        = number
  default     = 80
}

variable "enable_https" {
  description = "Enable HTTPS on load balancer"
  type        = bool
  default     = true
}

variable "certificate_name" {
  description = "SSL certificate name"
  type        = string
  default     = ""
}

variable "certificate_path" {
  description = "Path to SSL certificate file"
  type        = string
  default     = ""
}

variable "private_key_path" {
  description = "Path to SSL private key file"
  type        = string
  default     = ""
}

variable "location" {
  description = "Hetzner Cloud location"
  type        = string
  default     = "nbg1" # Nuremberg
}

variable "dns_servers" {
  description = "DNS servers for network"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Terraform = "true"
    Environment = "prod"
  }
}
