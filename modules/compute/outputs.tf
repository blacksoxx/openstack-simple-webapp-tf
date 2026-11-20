output "instance_id" {
  value       = openstack_compute_instance_v2.webapp.id
  description = "UUID of the Nova compute instance."
}

output "private_ip" {
  value       = openstack_networking_port_v2.webapp.all_fixed_ips[0]
  description = "Private IPv4 address assigned to the instance port."
}

output "floating_ip" {
  value       = openstack_networking_floatingip_v2.webapp.address
  description = "Floating IPv4 address associated with the instance port."
}

output "webapp_url" {
  value       = "http://${openstack_networking_floatingip_v2.webapp.address}"
  description = "HTTP endpoint URL for the web application."
}
