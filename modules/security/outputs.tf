output "security_group_id" {
  value       = openstack_networking_secgroup_v2.webapp.id
  description = "UUID of the web application security group."
}

output "security_group_name" {
  value       = openstack_networking_secgroup_v2.webapp.name
  description = "Name of the web application security group."
}
