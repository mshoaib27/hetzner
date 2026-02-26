output "network_id" {
  description = "Network ID"
  value       = hcloud_network.main.id
}

output "network_ip_range" {
  description = "Network IP range"
  value       = hcloud_network.main.ip_range
}

output "servers" {
  description = "Server details"
  value = {
    for server in hcloud_server.main : server.name => {
      id              = server.id
      public_ipv4     = server.public_net[0].ipv4.ip
      public_ipv6     = server.public_net[0].ipv6.ip
      private_ip      = server.network[0].ip
    }
  }
}

output "floating_ips" {
  description = "Floating IP addresses"
  value = {
    for fip in hcloud_floating_ip.main : fip.name => {
      id       = fip.id
      ip       = fip.ip_address
      server_id = fip.server_id
    }
  }
}

output "volumes" {
  description = "Volume details"
  value = {
    for vol in hcloud_volume.storage : vol.name => {
      id       = vol.id
      size     = vol.size
      location = vol.location
    }
  }
}

output "load_balancer" {
  description = "Load balancer details"
  value = {
    id              = hcloud_load_balancer.main.id
    name            = hcloud_load_balancer.main.name
    public_ipv4     = hcloud_load_balancer.main.public_net[0].ipv4.ip
    public_ipv6     = hcloud_load_balancer.main.public_net[0].ipv6.ip
    private_ip      = hcloud_load_balancer_network.main.ip
    target_group_id = hcloud_load_balancer_target_group.main.id
  }
}

output "certificate" {
  description = "SSL Certificate details"
  value = var.enable_https && var.certificate_name != "" ? {
    id     = hcloud_managed_certificate.main[0].id
    name   = hcloud_managed_certificate.main[0].name
    domain = hcloud_managed_certificate.main[0].domain_names[0]
  } : null
}

output "firewall_id" {
  description = "Firewall ID"
  value       = hcloud_firewall.main.id
}

output "firewall_name" {
  description = "Firewall name"
  value       = hcloud_firewall.main.name
}

output "ssh_command" {
  description = "SSH command to connect to first server"
  value       = "ssh root@${hcloud_server.main[0].public_net[0].ipv4.ip}"
}

output "load_balancer_http_url" {
  description = "Load balancer HTTP URL"
  value       = "http://${hcloud_load_balancer.main.public_net[0].ipv4.ip}"
}

output "load_balancer_https_url" {
  description = "Load balancer HTTPS URL"
  value       = var.enable_https ? "https://${hcloud_load_balancer.main.public_net[0].ipv4.ip}" : null
}
