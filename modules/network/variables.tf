variable "name_prefix" {
  type        = string
  description = "Prefix applied to all network resources."
}

variable "subnet_cidr" {
  type        = string
  description = "IPv4 CIDR block for the private subnet."
  default     = "10.240.10.0/24"
}

variable "dns_nameservers" {
  type        = list(string)
  description = "DNS nameservers assigned to the subnet."
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "external_network_name" {
  type        = string
  description = "Name of the external Neutron network used for router gateway and Floating IPs."
  default     = "public"
}
