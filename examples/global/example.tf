##-----------------------------------------------------------------------------
## Provider
##-----------------------------------------------------------------------------
provider "azurerm" {
  features {}
}

locals {
  # Regions of the regional load balancers (any public region) and the
  # Global load balancer's home region (must be a Global tier home region).
  regions     = ["canadacentral"]
  home_region = "eastus2"
}

##-----------------------------------------------------------------------------
## Resource Group
##-----------------------------------------------------------------------------
module "resource_group" {
  source      = "terraform-az-modules/resource-group/azurerm"
  version     = "1.0.4"
  name        = "app"
  environment = "qa"
  label_order = ["environment", "name", "location"]
  location    = local.home_region
  extra_tags  = {
    "CreatedBy" = "ayush"
  }
}

##-----------------------------------------------------------------------------
## Regional Load Balancers (one per region)
## Public Standard load balancers with a health probe and a rule on port 80.
## Add the backend VMs with enable_ni_association and network_interface_id_association.
##-----------------------------------------------------------------------------
module "regional_load_balancer" {
  source   = "../.."
  for_each = toset(local.regions)

  name                = "app"
  environment         = "qa"
  location            = each.value
  resource_group_name = module.resource_group.resource_group_name

  lb_sku      = "Standard"
  lb_sku_tier = "Regional" # default
  frontend_ip_configurations = [
    {
      name                          = "regional-frontend"
      private_ip_address_allocation = "Dynamic"
    }
  ]

  public_ip_enabled = true
  ip_count          = 1
  sku               = "Standard"
  allocation_method = "Static"
  ip_version        = "IPv4"

  is_enable_backend_pool = true
  lb_probe = {
    http = ["Tcp", "80"]
  }
  lb_port = {
    http = ["80", "Tcp", "80"]
  }
  extra_tags  = {
    "CreatedBy" = "ayush"
  }
}

##-----------------------------------------------------------------------------
## Global (Cross-region) Load Balancer
## One global public IP; its backends are the regional load balancer frontends.
##-----------------------------------------------------------------------------
module "global_load_balancer" {
  source = "../.."

  name                = "app-global"
  environment         = "qa"
  location            = local.home_region
  resource_group_name = module.resource_group.resource_group_name

  lb_sku      = "Standard"
  lb_sku_tier = "Global"
  frontend_ip_configurations = [
    {
      name                          = "global-frontend"
      private_ip_address_allocation = "Dynamic" # ignored for a public frontend
    }
  ]

  public_ip_enabled = true
  ip_count          = 1
  sku               = "Standard"
  allocation_method = "Static"
  ip_version        = "IPv4"

  is_enable_backend_pool = true
  global_backend_frontend_ip_configuration_ids = {
    for region, lb in module.regional_load_balancer : region => lb.azurerm_lb_frontend_ip_configuration_ids["regional-frontend"]
  }

  # Backend port must match the frontend port of the regional rules. No lb_probe:
  # the Global load balancer uses the regional health probes.
  lb_port = {
    http = ["80", "Tcp", "80"]
  }

  # Global rules do not support TCP reset. idle_timeout_in_minutes only sets
  # the Global public IP.
  lb_rule_load_distribution = "Default"
  extra_tags  = {
    "CreatedBy" = "ayush"
  }
}
