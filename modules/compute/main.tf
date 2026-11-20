data "openstack_images_image_v2" "vm_image" {
  name        = var.image_name
  most_recent = true
}

resource "openstack_networking_port_v2" "webapp" {
  name               = "${var.name_prefix}-port"
  network_id         = var.network_id
  admin_state_up     = true
  security_group_ids = var.security_group_ids

  fixed_ip {
    subnet_id = var.subnet_id
  }
}

resource "openstack_blockstorage_volume_v3" "app_data" {
  name = "${var.name_prefix}-data-vol"
  size = var.data_volume_size_gb
}

resource "openstack_compute_instance_v2" "webapp" {
  name        = "${var.name_prefix}-vm"
  image_id    = data.openstack_images_image_v2.vm_image.id
  flavor_name = var.flavor_name
  key_pair    = var.key_pair_name

  user_data = templatefile("${path.module}/cloud-init.tftpl", {
    app_title     = var.app_title
    instance_name = "${var.name_prefix}-vm"
  })

  network {
    port = openstack_networking_port_v2.webapp.id
  }
}

resource "openstack_compute_volume_attach_v2" "app_data" {
  instance_id = openstack_compute_instance_v2.webapp.id
  volume_id   = openstack_blockstorage_volume_v3.app_data.id
  device      = "/dev/vdb"
}

resource "openstack_networking_floatingip_v2" "webapp" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "webapp" {
  floating_ip = openstack_networking_floatingip_v2.webapp.address
  port_id     = openstack_networking_port_v2.webapp.id
}
