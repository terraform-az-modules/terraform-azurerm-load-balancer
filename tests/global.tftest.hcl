# Plan-only tests with a mocked azurerm provider: no Azure credentials needed.
mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  name                = "app"
  environment         = "test"
  location            = "canadacentral"
  resource_group_name = "rg-test"
  lb_sku              = "Standard"
  sku                 = "Standard"
  public_ip_enabled   = true
  ip_count            = 1
  allocation_method   = "Static"
  ip_version          = "IPv4"
  frontend_ip_configurations = [{
    name                          = "frontend"
    private_ip_address_allocation = "Dynamic"
  }]
  is_enable_backend_pool = true
  lb_port                = { http = ["80", "Tcp", "80"] }
}

run "regional_is_default" {
  command = plan

  variables {
    zones    = ["1", "2", "3"]
    lb_probe = { http = ["Tcp", "80"] }
  }

  assert {
    condition     = azurerm_lb.load-balancer[0].sku_tier == "Regional" && azurerm_public_ip.default[0].sku_tier == "Regional"
    error_message = "lb_sku_tier must default to Regional."
  }

  assert {
    condition     = length(azurerm_lb_probe.load-balancer) == 1 && length(azurerm_lb_backend_address_pool_address.global) == 0
    error_message = "Regional plan must keep its probe and add no global backend addresses."
  }

  assert {
    condition     = length(azurerm_public_ip.default[0].zones) == 3
    error_message = "Regional public IP must keep its zones."
  }
}

run "global_load_balancer" {
  command = plan

  variables {
    lb_sku_tier = "Global"
    location    = "eastus2"
    zones       = ["1", "2", "3"] # ignored for Global
    global_backend_frontend_ip_configuration_ids = {
      eastus = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend"
      westeu = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-weu/frontendIPConfigurations/frontend"
    }
  }

  assert {
    condition     = azurerm_lb.load-balancer[0].sku_tier == "Global" && azurerm_public_ip.default[0].sku_tier == "Global"
    error_message = "Global tier must be set on the load balancer and its public IP."
  }

  assert {
    condition     = length(azurerm_lb_backend_address_pool_address.global) == 2
    error_message = "Each regional frontend must become a backend address."
  }

  assert {
    condition     = length(azurerm_lb_rule.load-balancer) == 0 && length(azapi_update_resource.global_rules) == 1 && azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].name == "http" && !contains(keys(azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties), "probe") && length(azurerm_lb_probe.load-balancer) == 0
    error_message = "Global rules must be created without a probe."
  }

  assert {
    condition     = !contains(keys(azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties), "idleTimeoutInMinutes") && !contains(keys(azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties), "disableOutboundSnat")
    error_message = "Global rules must not send idleTimeoutInMinutes or disableOutboundSnat (Azure rejects idle timeout on Global rules)."
  }

  assert {
    condition     = azurerm_public_ip.default[0].zones == null
    error_message = "Global public IP must not be zonal."
  }
}

run "regional_rule_without_probe" {
  command = plan

  variables {
    lb_probe = {}
  }

  assert {
    condition     = azurerm_lb_rule.load-balancer[0].probe_id == null && azurerm_lb.load-balancer[0].sku_tier == "Regional"
    error_message = "A regional rule without lb_probe must plan with no probe."
  }
}

run "global_rule_options" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "eastus2"
    lb_rule_tcp_reset_enabled                    = true
    lb_rule_load_distribution                    = "SourceIP"
    floating_ip_enabled                          = true
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  assert {
    condition     = azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties.enableTcpReset == false && azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties.loadDistribution == "SourceIP" && azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties.enableFloatingIP == true && azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties.frontendPort == 80 && azapi_update_resource.global_rules[0].body.properties.loadBalancingRules[0].properties.protocol == "Tcp"
    error_message = "Global rules must disable unsupported TCP reset while forwarding supported rule options."
  }
}

run "global_rejects_ha_ports" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "eastus2"
    lb_port                                      = { ha = ["0", "All", "0"] }
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "global_rejects_probe" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "eastus2"
    lb_probe                                     = { http = ["Tcp", "80"] }
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "global_needs_backends" {
  command = plan

  variables {
    lb_sku_tier = "Global"
    location    = "eastus2"
  }

  expect_failures = [var.lb_sku_tier]
}

run "regional_rejects_global_backends" {
  command = plan

  variables {
    lb_probe                                     = { http = ["Tcp", "80"] }
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "public_rejects_idle_timeout_over_30" {
  command = plan

  variables {
    lb_probe                = { http = ["Tcp", "80"] }
    idle_timeout_in_minutes = 31
  }

  expect_failures = [var.idle_timeout_in_minutes]
}

run "global_rejects_idle_timeout_over_30" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "eastus2"
    idle_timeout_in_minutes                      = 45
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.idle_timeout_in_minutes]
}

run "internal_keeps_idle_timeout_up_to_100" {
  command = plan

  variables {
    public_ip_enabled       = false
    ip_count                = 0
    idle_timeout_in_minutes = 60
    lb_probe                = { http = ["Tcp", "80"] }
    frontend_ip_configurations = [{
      name                          = "internal"
      private_ip_address_allocation = "Dynamic"
      subnet_id                     = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet"
    }]
  }

  assert {
    condition     = azurerm_lb_rule.load-balancer[0].idle_timeout_in_minutes == 60
    error_message = "An internal load balancer must keep accepting idle timeouts above 30."
  }
}

run "rejects_bad_load_distribution" {
  command = plan

  variables {
    lb_probe                  = { http = ["Tcp", "80"] }
    lb_rule_load_distribution = "RoundRobin"
  }

  expect_failures = [var.lb_rule_load_distribution]
}

run "global_rejects_canadacentral" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "canadacentral"
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-cc/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "global_accepts_home_region_display_name" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "East US 2"
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-cc/frontendIPConfigurations/frontend" }
  }

  assert {
    condition     = azurerm_lb.load-balancer[0].sku_tier == "Global"
    error_message = "A home region display name must be accepted."
  }
}

run "global_public_ip_standard_global" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    location                                     = "westeurope"
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-cc/frontendIPConfigurations/frontend" }
  }

  assert {
    condition     = azurerm_public_ip.default[0].sku == "Standard" && azurerm_public_ip.default[0].sku_tier == "Global" && azurerm_public_ip.default[0].allocation_method == "Static"
    error_message = "The Global public IP must be Standard SKU, Global tier, Static."
  }

  assert {
    condition     = azurerm_lb.load-balancer[0].sku == "Standard" && length(azurerm_lb_backend_address_pool.load-balancer) == 1 && length(azurerm_lb_backend_address_pool_address.global) == 1 && length(azapi_update_resource.global_rules) == 1 && length(azurerm_lb_rule.load-balancer) == 0 && length(azurerm_lb_probe.load-balancer) == 0
    error_message = "Global load balancer must have a Standard LB, a backend pool with the regional frontend, and rules without probes."
  }
}

run "regional_in_canadacentral" {
  command = plan

  variables {
    location = "canadacentral"
    lb_probe = { http = ["Tcp", "80"] }
  }

  assert {
    condition     = azurerm_lb.load-balancer[0].sku_tier == "Regional" && azurerm_lb.load-balancer[0].location == "canadacentral" && azurerm_public_ip.default[0].location == "canadacentral"
    error_message = "A Regional load balancer must still deploy in canadacentral."
  }
}

run "regional_rule_keeps_idle_timeout" {
  command = plan

  variables {
    location                = "canadacentral"
    lb_probe                = { http = ["Tcp", "80"] }
    idle_timeout_in_minutes = 20
  }

  assert {
    condition     = length(azapi_update_resource.global_rules) == 0 && azurerm_lb_rule.load-balancer[0].idle_timeout_in_minutes == 20 && length(azurerm_lb_probe.load-balancer) == 1
    error_message = "Regional rules must stay on azurerm_lb_rule with idle timeout and probe."
  }
}
