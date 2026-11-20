variable "name_prefix" {
  type        = string
  description = "Prefix applied to security group resources."
}

variable "allowed_web_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed inbound TCP 80 and TCP 443."
  default     = ["0.0.0.0/0"]
}

variable "enable_ssh" {
  type        = bool
  description = "Enable inbound TCP 22 SSH access."
  default     = false
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed inbound TCP 22 when enable_ssh is true."
  default     = []
}
