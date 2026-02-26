# Hetzner Cloud Terraform Deployment

Complete Terraform configuration to deploy a production-ready infrastructure on Hetzner Cloud with:
- Virtual Private Cloud (Network)
- Servers
- Storage Volumes
- Load Balancer
- SSL Certificates
- Firewall with security rules
- Floating IP addresses

## Prerequisites

1. **Terraform** (>= 1.0): [Download](https://www.terraform.io/downloads.html)
2. **Hetzner Cloud Account** with API token: [Get token](https://console.hetzner.cloud)
3. **Hetzner CLI** (optional): For additional management

## Quick Start

### 1. Clone or create the project
```bash
mkdir hetzner-terraform
cd hetzner-terraform
```

### 2. Set up variables
```bash
# Copy the example file
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
# OR
vim terraform.tfvars
```

Make sure to update:
- `hcloud_token`: Your Hetzner Cloud API token
- `certificate_name`: Your domain name for HTTPS
- `project_name`: Your project identifier
- Other variables as needed

### 3. Initialize Terraform
```bash
terraform init
```

### 4. Review the plan
```bash
terraform plan
```

This shows all resources that will be created.

### 5. Apply configuration
```bash
terraform apply
```

Confirm when prompted with `yes`.

### 6. View outputs
```bash
terraform output
```

## Resource Details

### Network
- Creates a private VPC with CIDR `10.0.0.0/8`
- Includes a subnet `10.0.0.0/16`
- All servers connected to this network

### Servers
- Creates N servers (default: 3)
- Type: `cx22` (adjustable)
- OS: Ubuntu 22.04 (adjustable)
- Assigned private IPs in VPC
- Public IPv4 and IPv6 addresses

### Volumes
- Creates N storage volumes (default: 2)
- Size: 50 GB each (adjustable)
- Automatically attached to servers
- Auto-mounted on boot

### Load Balancer
- High-availability load balancer (lb11)
- HTTP/HTTPS support
- Health checks on backend servers
- Sticky sessions support
- Auto-redirect HTTP to HTTPS

### Certificate
- Managed SSL certificate from Hetzner
- Automatic renewal
- Applied to load balancer HTTPS listener

### Firewall
- SSH access (22)
- HTTP access (80)
- HTTPS access (443)
- DNS support (53)
- Internal network communication
- All outbound traffic allowed

### Floating IPs
- One per server
- Allows server replacement without IP change
- Useful for failover scenarios

## Management Commands

### View current state
```bash
terraform show
terraform state list
```

### Modify resources
Edit `terraform.tfvars` then:
```bash
terraform plan
terraform apply
```

### Scale servers
Change `server_count` in `terraform.tfvars`:
```hcl
server_count = 5  # Examples: add more servers
```

Then apply:
```bash
terraform apply
```

### Destroy resources
```bash
terraform destroy
```

Confirm when prompted with `yes`.

## Variables Reference

| Variable | Default | Description |
|----------|---------|-------------|
| `hcloud_token` | - | Hetzner Cloud API token (required) |
| `project_name` | myapp | Project identifier |
| `environment` | prod | Environment name |
| `network_cidr` | 10.0.0.0/8 | Network CIDR block |
| `server_count` | 3 | Number of servers |
| `server_type` | cx22 | Server type |
| `server_image` | ubuntu-22.04 | OS image |
| `volume_count` | 2 | Number of volumes |
| `volume_size` | 50 | Volume size in GB |
| `enable_https` | true | Enable HTTPS on LB |
| `certificate_name` | "" | Domain for certificate |
| `location` | nbg1 | Hetzner location |

## Server Types

Popular options:
- `cx11`: 1 vCPU, 1 GB RAM
- `cx21`: 2 vCPU, 4 GB RAM
- `cx22`: 2 vCPU, 8 GB RAM
- `cx31`: 2 vCPU, 16 GB RAM
- `cx41`: 4 vCPU, 32 GB RAM

## Locations

- `nbg1`: Nuremberg, Germany
- `fsn1`: Falkenstein, Germany
- `hel1`: Helsinki, Finland
- `ash`: Ashburn, USA

## OS Images

- `ubuntu-22.04`
- `ubuntu-20.04`
- `debian-12`
- `debian-11`
- `centos-8`
- `alma-9`
- `rocky-9`

## Outputs

After deployment, retrieve connection info:

```bash
# SSH to first server
$(terraform output -raw ssh_command)

# Get load balancer IP
terraform output load_balancer

# Get all floating IPs
terraform output floating_ips

# Get server details
terraform output servers
```

## Security Considerations

⚠️ **Important for Production:**

1. **SSH Access**: The firewall currently allows SSH from anywhere. Restrict this:
   ```hcl
   source_ips = ["YOUR.IP.ADDRESS/32"]
   ```

2. **Use tfvars securely**:
   - Never commit `terraform.tfvars` to git
   - Add to `.gitignore`:
     ```
     terraform.tfvars
     *.tfstate
     *.tfstate.backup
     .terraform/
     ```

3. **Use Remote State**: For team collaboration:
   ```hcl
   terraform {
     backend "s3" {
       bucket = "your-bucket"
       key    = "terraform.tfstate"
     }
   }
   ```

4. **Restrict firewall rules** based on your needs
5. **Use strong SSH keys**
6. **Enable 2FA** on Hetzner account

## Cost Estimation

Rough monthly costs (as of Feb 2025):
- cx22 Server: ~€6.90 each
- 50GB Volume: ~€2.00 each
- Load Balancer: ~€5.00
- Floating IP: Free

**Example (3 servers, 2 volumes, 1 LB): ~€36/month**

## Troubleshooting

### Error: "unauthorized"
- Check `hcloud_token` in `terraform.tfvars`
- Verify token is valid in Hetzner Console

### Network timeout
- Check firewall rules allow your IP for SSH
- Verify servers are running in Hetzner Console

### State lock issues
```bash
terraform force-unlock <LOCK_ID>
```

### Check resource status
```bash
terraform state show <resource_name>
```

## Next Steps

1. Add DNS records pointing to load balancer IP
2. Deploy applications to servers
3. Configure monitoring and alerting
4. Set up CI/CD pipelines
5. Implement backup strategy
6. Configure log aggregation

## References

- [Hetzner Cloud Terraform Provider](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs)
- [Terraform Documentation](https://www.terraform.io/docs)
- [Hetzner Cloud API](https://docs.hetzner.cloud)

## License

This Terraform configuration is provided as-is for use with Hetzner Cloud.
