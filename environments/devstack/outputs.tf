output "webapp_url" {
  value       = module.compute.webapp_url
  description = "URL of the deployed web application."
}

output "floating_ip" {
  value       = module.compute.floating_ip
  description = "Floating IP assigned to the web application VM."
}

output "private_ip" {
  value       = module.compute.private_ip
  description = "Private IP assigned to the web application VM."
}

output "instance_id" {
  value       = module.compute.instance_id
  description = "ID of the Nova compute instance."
}
