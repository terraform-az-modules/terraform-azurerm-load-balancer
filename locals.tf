##-----------------------------------------------------------------------------
## Locals
##-----------------------------------------------------------------------------
locals {
  name      = var.custom_name != null ? var.custom_name : module.labels.id
  is_global = var.lb_sku_tier == "Global"
}
