variable "name_prefix" {
  type        = string
  description = "Name prefix for resources in the DevStack environment."
  default     = "devstack-webapp"
}

variable "external_network_name" {
  type        = string
  description = "Name of the external Neutron network in DevStack."
  default     = "public"
}

variable "subnet_cidr" {
  type        = string
  description = "Private subnet IPv4 CIDR block."
  default     = "10.240.10.0/24"
}

variable "image_name" {
  type        = string
  description = "Glance image name in DevStack."
  default     = "ubuntu-24.04-server-cloudimg-amd64"
}

variable "flavor_name" {
  type        = string
  description = "Nova flavor name in DevStack."
  default     = "m1.small"
}

variable "key_pair_name" {
  type        = string
  description = "Optional Nova keypair name."
  default     = null
}

variable "allowed_web_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed inbound HTTP and HTTPS."
  default     = ["0.0.0.0/0"]
}

variable "enable_ssh" {
  type        = bool
  description = "Enable inbound SSH access."
  default     = false
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed inbound SSH when enable_ssh is true."
  default     = []
}

variable "data_volume_size_gb" {
  type        = number
  description = "Size in GB of the Cinder data volume."
  default     = 10
}

variable "app_title" {
  type        = string
  description = "Title displayed on the web application page."
  default     = "OpenStack DevStack Web App"
}
