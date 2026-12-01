output "global_public_ip_address" {
  description = "Global (anycast) public IP address of the cross-region load balancer."
  value       = module.global_load_balancer.azurerm_lb_ip_address
}

output "global_load_balancer_id" {
  description = "Id of the Global load balancer."
  value       = module.global_load_balancer.azurerm_lb_id
}

output "regional_public_ip_addresses" {
  description = "Public IP address of each regional load balancer, by region."
  value       = { for region, lb in module.regional_load_balancer : region => lb.azurerm_lb_ip_address }
}
