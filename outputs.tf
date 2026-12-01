##-----------------------------------------------------------------------------
## Outputs
##-----------------------------------------------------------------------------
output "azurerm_lb_backend_address_pool_id" {
  description = "the id for the azurerm_lb_backend_address_pool resource"
  value       = var.is_enable_backend_pool ? azurerm_lb_backend_address_pool.load-balancer[0].id : null
}

output "azurerm_lb_frontend_ip_configuration" {
  description = "the frontend_ip_configuration for the azurerm_lb resource"
  value       = try(azurerm_lb.load-balancer[0].frontend_ip_configuration, null)
}

output "azurerm_lb_id" {
  description = "the id for the azurerm_lb resource"
  value       = try(azurerm_lb.load-balancer[0].id, null)
}

output "azurerm_lb_nat_rule_ids" {
  description = "the ids for the azurerm_lb_nat_rule resources"
  value       = try(azurerm_lb_nat_rule.load-balancer[*].id, null)
}

output "azurerm_lb_probe_ids" {
  description = "the ids for the azurerm_lb_probe resources"
  value       = try(azurerm_lb_probe.load-balancer[*].id, null)
}

output "azurerm_lb_ip_address" {
  description = "The Public IP address for the Load Balancer"
  value       = var.public_ip_enabled ? try(azurerm_public_ip.default[0].ip_address, null) : null
}

output "azurerm_public_ip_id" {
  description = "the id for the azurerm_lb_public_ip resource"
  value       = var.public_ip_enabled ? try(azurerm_public_ip.default[0].id, null) : null
}

output "azurerm_lb_sku_tier" {
  description = "The SKU tier of the load balancer: Regional or Global."
  value       = try(azurerm_lb.load-balancer[0].sku_tier, null)
}

output "azurerm_lb_frontend_ip_configuration_ids" {
  description = "Map of frontend IP configuration name => id. A regional public load balancer's id is the backend address of a Global load balancer."
  value       = try({ for f in azurerm_lb.load-balancer[0].frontend_ip_configuration : f.name => f.id }, {})
}

output "azurerm_lb_backend_address_pool_address_ids" {
  description = "Global only: map of backend address name => id (the regional load balancer frontends in the backend pool)."
  value       = { for k, v in azurerm_lb_backend_address_pool_address.global : k => v.id }
}

output "azurerm_lb_rule_ids" {
  description = "the ids of the load balancing rules (Regional: azurerm_lb_rule; Global: set on the load balancer through azapi_update_resource)"
  value       = concat(azurerm_lb_rule.load-balancer[*].id, length(azapi_update_resource.global_rules) == 0 ? [] : [for name in keys(var.lb_port) : "${azurerm_lb.load-balancer[0].id}/loadBalancingRules/${name}"])
}
