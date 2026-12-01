# Plan-only tests with a mocked azurerm provider: no Azure credentials needed.
mock_provider "azurerm" {}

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
    condition     = azurerm_lb_rule.load-balancer[0].probe_id == null && length(azurerm_lb_probe.load-balancer) == 0
    error_message = "Global rules must not have a probe."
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
    lb_rule_tcp_reset_enabled                    = true
    lb_rule_load_distribution                    = "SourceIP"
    floating_ip_enabled                          = true
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  assert {
    condition     = azurerm_lb_rule.load-balancer[0].tcp_reset_enabled == true && azurerm_lb_rule.load-balancer[0].load_distribution == "SourceIP" && azurerm_lb_rule.load-balancer[0].floating_ip_enabled == true
    error_message = "Rule options must reach the Global rule."
  }
}

run "global_rejects_ha_ports" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    lb_port                                      = { ha = ["0", "All", "0"] }
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "global_rejects_probe" {
  command = plan

  variables {
    lb_sku_tier                                  = "Global"
    lb_probe                                     = { http = ["Tcp", "80"] }
    global_backend_frontend_ip_configuration_ids = { a = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/loadBalancers/lb-eus/frontendIPConfigurations/frontend" }
  }

  expect_failures = [var.lb_sku_tier]
}

run "global_needs_backends" {
  command = plan

  variables {
    lb_sku_tier = "Global"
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
