resource "openstack_networking_secgroup_v2" "webapp" {
  name                 = "${var.name_prefix}-sg"
  description          = "Security group for web application access"
  delete_default_rules = true
}

resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.webapp.id
}

resource "openstack_networking_secgroup_rule_v2" "ingress_http" {
  for_each          = toset(var.allowed_web_cidrs)
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = each.value
  security_group_id = openstack_networking_secgroup_v2.webapp.id
}

resource "openstack_networking_secgroup_rule_v2" "ingress_https" {
  for_each          = toset(var.allowed_web_cidrs)
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 443
  port_range_max    = 443
  remote_ip_prefix  = each.value
  security_group_id = openstack_networking_secgroup_v2.webapp.id
}

resource "openstack_networking_secgroup_rule_v2" "ingress_ssh" {
  for_each          = var.enable_ssh ? toset(var.allowed_ssh_cidrs) : toset([])
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = each.value
  security_group_id = openstack_networking_secgroup_v2.webapp.id
}
