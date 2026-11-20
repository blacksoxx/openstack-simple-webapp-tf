output "network_id" {
  value       = openstack_networking_network_v2.private.id
  description = "UUID of the private Neutron network."
}

output "subnet_id" {
  value       = openstack_networking_subnet_v2.private.id
  description = "UUID of the private Neutron subnet."
}

output "external_network_name" {
  value       = data.openstack_networking_network_v2.external.name
  description = "Name of the external Neutron network."
}
