# ============================================
# NETWORK
# ============================================

resource "hcloud_network" "main" {
  name       = "${var.project_name}-network"
  ip_range   = var.network_cidr
  labels     = var.tags
}

resource "hcloud_network_subnet" "main" {
  network_id        = hcloud_network.main.id
  type              = "cloud"
  network_zone      = "eu-central"
  ip_range          = "10.0.0.0/16"
}

# ============================================
# VOLUMES
# ============================================

resource "hcloud_volume" "storage" {
  count             = var.volume_count
  name              = "${var.project_name}-volume-${count.index + 1}"
  size              = var.volume_size
  location          = var.location
  labels            = var.tags
  format            = "linux"
}

# ============================================
# SERVERS
# ============================================

resource "hcloud_server" "main" {
  count              = var.server_count
  name               = "${var.project_name}-server-${count.index + 1}"
  image              = var.server_image
  server_type        = var.server_type
  location           = var.location
  public_net {
    ipv4_enabled = true
    ipv6_enabled = true
  }
  network {
    network_id = hcloud_network.main.id
    ip         = "10.0.0.${count.index + 2}"
  }
  labels = merge(
    var.tags,
    {
      Name = "${var.project_name}-server-${count.index + 1}"
    }
  )

  depends_on = [hcloud_network_subnet.main]
}

# ============================================
# ATTACH VOLUMES TO SERVERS
# ============================================

resource "hcloud_volume_attachment" "main" {
  count      = min(var.server_count, var.volume_count)
  volume_id  = hcloud_volume.storage[count.index].id
  server_id  = hcloud_server.main[count.index].id
  automount  = true
}

# ============================================
# FLOATING IPs
# ============================================

resource "hcloud_floating_ip" "main" {
  count         = var.server_count
  type          = "ipv4"
  location      = var.location
  server_id     = hcloud_server.main[count.index].id
  name          = "${var.project_name}-floating-ip-${count.index + 1}"
  labels        = var.tags
}

# ============================================
# LOAD BALANCER
# ============================================

resource "hcloud_load_balancer" "main" {
  name               = "${var.project_name}-lb"
  load_balancer_type = "lb11"
  location           = var.location
  network_zone       = "eu-central"
  labels             = var.tags

  depends_on = [hcloud_network_subnet.main]
}

# Attach load balancer to network
resource "hcloud_load_balancer_network" "main" {
  load_balancer_id = hcloud_load_balancer.main.id
  network_id       = hcloud_network.main.id
  ip               = "10.0.1.2"
}

# Load balancer target group
resource "hcloud_load_balancer_target_group" "main" {
  load_balancer_id = hcloud_load_balancer.main.id
  name             = "${var.project_name}-target-group"
  protocol         = "tcp"
  session_stickiness = false
  health_check {
    protocol = "tcp"
    port     = 80
    interval = 15
    timeout  = 10
  }
}

# Add servers as targets
resource "hcloud_load_balancer_target" "servers" {
  count            = var.server_count
  type             = "server"
  load_balancer_id = hcloud_load_balancer.main.id
  server_id        = hcloud_server.main[count.index].id
  label_selector   = "Name=${hcloud_server.main[count.index].name}"
}

# Assign target group
resource "hcloud_load_balancer_target_group_assignment" "main" {
  load_balancer_target_group_id = hcloud_load_balancer_target_group.main.id
  target_id                     = hcloud_load_balancer_target_group.main.id
}

# Load balancer service (HTTP)
resource "hcloud_load_balancer_service" "http" {
  load_balancer_id = hcloud_load_balancer.main.id
  protocol         = "tcp"
  listen_port      = 80
  destination_port = 80
  proxyprotocol    = false
  http {
    redirect_http = var.enable_https ? 443 : 0
    sticky_sessions = false
    cookie_name     = "HCLBSTICKY"
    certificates    = var.enable_https && var.certificate_name != "" ? [hcloud_managed_certificate.main[0].id] : []
    health_check {
      protocol = "http"
      port     = 80
      domain   = ""
      path     = "/"
      interval = 15
      timeout  = 10
    }
  }
}

# Load balancer service (HTTPS)
resource "hcloud_load_balancer_service" "https" {
  count            = var.enable_https ? 1 : 0
  load_balancer_id = hcloud_load_balancer.main.id
  protocol         = "tcp"
  listen_port      = 443
  destination_port = 443
  proxyprotocol    = false
  http {
    sticky_sessions = false
    cookie_name     = "HCLBSTICKY"
    certificates    = var.certificate_name != "" ? [hcloud_managed_certificate.main[0].id] : []
    health_check {
      protocol = "http"
      port     = 80
      domain   = ""
      path     = "/"
      interval = 15
      timeout  = 10
    }
  }
  depends_on = [hcloud_load_balancer_service.http]
}

# ============================================
# MANAGED CERTIFICATE
# ============================================

resource "hcloud_managed_certificate" "main" {
  count       = var.enable_https && var.certificate_name != "" ? 1 : 0
  name        = "${var.project_name}-cert"
  domain_names = [var.certificate_name]
  labels      = var.tags
}

# ============================================
# FIREWALL
# ============================================

resource "hcloud_firewall" "main" {
  name   = "${var.project_name}-firewall"
  labels = var.tags

  # Allow SSH from anywhere (restrict this in production)
  rule {
    direction = "in"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "tcp"
    port     = "22"
  }

  # Allow HTTP
  rule {
    direction = "in"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "tcp"
    port     = "80"
  }

  # Allow HTTPS
  rule {
    direction = "in"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "tcp"
    port     = "443"
  }

  # Allow DNS
  rule {
    direction = "in"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "tcp"
    port     = "53"
  }

  rule {
    direction = "in"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "udp"
    port     = "53"
  }

  # Allow communication within network
  rule {
    direction       = "in"
    source_ips      = ["10.0.0.0/8"]
    protocol        = "tcp"
    port            = "1:65535"
  }

  rule {
    direction       = "in"
    source_ips      = ["10.0.0.0/8"]
    protocol        = "udp"
    port            = "1:65535"
  }

  # Allow outbound traffic (all)
  rule {
    direction = "out"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "tcp"
    port     = "1:65535"
  }

  rule {
    direction = "out"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "udp"
    port     = "1:65535"
  }

  rule {
    direction = "out"
    destination_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
    protocol = "icmp"
  }
}

# ============================================
# ATTACH FIREWALL TO SERVERS
# ============================================

resource "hcloud_firewall_attachment" "servers" {
  count       = var.server_count
  firewall_id = hcloud_firewall.main.id
  server_ids  = [hcloud_server.main[count.index].id]
}

# ============================================
# ATTACH FIREWALL TO LOAD BALANCER
# ============================================

resource "hcloud_firewall_attachment" "load_balancer" {
  firewall_id       = hcloud_firewall.main.id
  label_selectors   = ["Terraform=true"]
}
