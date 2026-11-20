variable "name_prefix" {
  type        = string
  description = "Prefix applied to compute, port, volume, and Floating IP resources."
}

variable "image_name" {
  type        = string
  description = "Glance image name for the compute instance."
}

variable "flavor_name" {
  type        = string
  description = "Nova flavor name for the compute instance."
  default     = "m1.small"
}

variable "network_id" {
  type        = string
  description = "UUID of the private Neutron network."
}

variable "subnet_id" {
  type        = string
  description = "UUID of the private Neutron subnet."
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group UUIDs applied to the instance port."
}

variable "external_network_name" {
  type        = string
  description = "Name of the external network pool for Floating IP allocation."
  default     = "public"
}

variable "key_pair_name" {
  type        = string
  description = "Optional Nova keypair name."
  default     = null
}

variable "data_volume_size_gb" {
  type        = number
  description = "Size in GB of the Cinder data volume."
  default     = 10
}

variable "app_title" {
  type        = string
  description = "Heading rendered by the web server."
  default     = "OpenStack Web App"
}
