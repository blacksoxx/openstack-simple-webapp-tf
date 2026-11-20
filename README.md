# OpenStack Containerized Web App & Lab Infrastructure (Modular Terraform)

A modular, reusable Terraform repository designed to deploy a secure, cloud-init bootstrapped web application onto **OpenStack** (tested against **DevStack** and production OpenStack clouds) using `terraform-provider-openstack` `~> 3.4.0`.

This setup provisions isolated tenant networking, strict zero-SSH-by-default security groups, persistent Cinder block storage, and a Nova compute instance with automated Nginx/container bootstrapping and Floating IP routing.

---

## Architecture Overview

![Architecture Diagram](architecture.jpg)

---

## Repository Structure

```text
.
├── environments/
│   └── devstack/
│       ├── main.tf                   # Wires network, security, and compute modules
│       ├── outputs.tf                # Exposes Floating IP, private IP, and web app URL
│       ├── terraform.tfvars.example  # Sample input variables for DevStack
│       ├── variables.tf              # Environment-level variable declarations
│       └── versions.tf               # Terraform & OpenStack provider constraints
├── modules/
│   ├── compute/
│   │   ├── cloud-init.tftpl          # Guest OS bootstrap (Nginx + volume mount)
│   │   ├── main.tf                   # Nova VM, Neutron port, Cinder volume, Floating IP
│   │   ├── outputs.tf                # Instance ID, IPs, and endpoint URL
│   │   ├── variables.tf              # Compute module inputs
│   │   └── versions.tf
│   ├── network/
│   │   ├── main.tf                   # Private Neutron network, subnet, and external router
│   │   ├── outputs.tf                # Network ID, subnet ID, external network name
│   │   ├── variables.tf              # Network module inputs
│   │   └── versions.tf
│   └── security/
│       ├── main.tf                   # Security group with strict ingress/egress rules
│       ├── outputs.tf                # Security group ID and name
│       ├── variables.tf              # Security module inputs
│       └── versions.tf
├── .gitignore
└── README.md
```

---

## Prerequisites

1. **Terraform** `>= 1.6.0` installed on your workstation or CI runner.
2. **OpenStack Environment** (DevStack or private OpenStack cloud) with valid Keystone v3 credentials (`openrc` or Application Credentials).
3. **Cloud-Init Enabled Glance Image:** DevStack defaults to *CirrOS*, which lacks `apt` and `nginx`. Upload a standard Ubuntu cloud image to Glance before applying:

```bash
source /opt/stack/devstack/openrc admin admin

wget -q https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img

openstack image create "ubuntu-24.04-server-cloudimg-amd64" \
  --file noble-server-cloudimg-amd64.img \
  --disk-format qcow2 \
  --container-format bare \
  --public
```

---

## Quick Start (DevStack / OpenStack)

### 1. Authenticate to OpenStack
Source your OpenStack credentials so Terraform automatically picks up `OS_AUTH_URL`, `OS_USERNAME`, `OS_PASSWORD`, and `OS_PROJECT_NAME`:

```bash
source /opt/stack/devstack/openrc admin admin
```

### 2. Configure Environment Variables
Navigate to the environment directory and create your `terraform.tfvars` file:

```bash
cd environments/devstack
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` if you need to customize the flavor, image name, or optionally enable SSH for debugging:

```hcl
name_prefix           = "devstack-webapp"
external_network_name = "public"
subnet_cidr           = "10.240.10.0/24"
image_name            = "ubuntu-24.04-server-cloudimg-amd64"
flavor_name           = "m1.small"
allowed_web_cidrs     = ["0.0.0.0/0"]
enable_ssh            = false
allowed_ssh_cidrs     = []
data_volume_size_gb   = 10
app_title             = "OpenStack DevStack Web App"
```

### 3. Initialize, Plan, and Apply

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### 4. Verify Deployment
Once `terraform apply` completes, Terraform prints the live application URL:

```bash
curl -I "$(terraform output -raw webapp_url)"
```

---

## Module Reference

### `modules/network`
Creates an isolated tenant network stack:
* `openstack_networking_network_v2` — Private Layer-2 tenant network.
* `openstack_networking_subnet_v2` — IPv4 subnet (`10.240.10.0/24` by default) with configurable DNS resolvers.
* `openstack_networking_router_v2` & `openstack_networking_router_interface_v2` — Routes outbound traffic and Floating IP NAT through the external network (`public`).

### `modules/security`
Enforces a least-privilege network perimeter (`delete_default_rules = true`):
* **Ingress:** Allows `TCP 80` and `TCP 443` from `allowed_web_cidrs`.
* **SSH (`TCP 22`):** Blocked by default (`enable_ssh = false`). Set `enable_ssh = true` and populate `allowed_ssh_cidrs` only when troubleshooting.
* **Egress:** Permits outbound IPv4 traffic for package updates, container pulls, and external API calls.

### `modules/compute`
Provisions compute, storage, and public reachability:
* `openstack_networking_port_v2` — Binds the security group directly to the VM's network port.
* `openstack_blockstorage_volume_v3` & `openstack_compute_volume_attach_v2` — Creates a persistent Cinder volume and attaches it at `/dev/vdb` (automatically formatted as `ext4` and mounted at `/mnt/app-data` via `cloud-init`).
* `openstack_compute_instance_v2` — Boots the instance and configures Nginx via `cloud-init.tftpl`.
* `openstack_networking_floatingip_v2` — Allocates and associates a Floating IP to expose the web app.

---

## Key Input Variables

| Variable | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `name_prefix` | `string` | `"devstack-webapp"` | Prefix applied to all created OpenStack resources. |
| `external_network_name` | `string` | `"public"` | External Neutron network pool for Floating IPs and router gateway. |
| `subnet_cidr` | `string` | `"10.240.10.0/24"` | IPv4 CIDR block for the private tenant subnet. |
| `image_name` | `string` | `"ubuntu-24.04-server-cloudimg-amd64"` | Glance image name used to boot the VM. |
| `flavor_name` | `string` | `"m1.small"` | Nova compute flavor size. |
| `allowed_web_cidrs` | `list(string)` | `["0.0.0.0/0"]` | CIDR ranges allowed inbound HTTP/HTTPS access. |
| `enable_ssh` | `bool` | `false` | Toggles inbound TCP 22 access. |
| `allowed_ssh_cidrs` | `list(string)` | `[]` | CIDR ranges allowed SSH access when `enable_ssh = true`. |
| `data_volume_size_gb` | `number` | `10` | Size (in GB) of the attached Cinder persistent volume. |
| `app_title` | `string` | `"OpenStack DevStack Web App"` | Heading rendered on the deployed web page. |

---

## Outputs

| Output | Description |
| :--- | :--- |
| `webapp_url` | Full HTTP URL (`http://<floating_ip>`) to reach the deployed application. |
| `floating_ip` | External Floating IP address assigned to the compute port. |
| `private_ip` | Internal tenant IP address assigned to the compute port. |
| `instance_id` | OpenStack Nova instance UUID. |

---

## Teardown

To destroy all provisioned resources cleanly without leaving orphaned Floating IPs or Cinder volumes:

```bash
cd environments/devstack
terraform destroy
```%