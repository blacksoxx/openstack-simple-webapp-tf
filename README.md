# OpenStack Simple Web App Terraform Repository

Modular Terraform configuration targeting OpenStack (including DevStack) using `terraform-provider-openstack` `~> 3.4.0`.

## Architecture

# Architecture

![Architecture Diagram](architecture.jpg)

## Repository Layout

- `modules/network`: Provisions the private Neutron network, IPv4 subnet, router, and external gateway interface.
- `modules/security`: Provisions the Neutron security group and ingress/egress rules for HTTP (80), HTTPS (443), and optional SSH (22).
- `modules/compute`: Provisions the Cinder block volume, Neutron port, Nova compute instance with `cloud-init` Nginx setup, volume attachment, and Neutron Floating IP association.
- `environments/devstack`: Root module wiring `network`, `security`, and `compute` for a DevStack environment.

## Deployment

```bash
cd environments/devstack
cp terraform.tfvars.example terraform.tfvars
source /opt/stack/devstack/openrc admin admin
terraform init
terraform plan
terraform apply
```
