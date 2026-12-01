# Global (cross-region) load balancer example

A public Standard regional load balancer in `canadacentral` behind one Global load balancer in the home region `eastus2`. Add more regions to `local.regions` for more regional load balancers.

> **Home region:** the Global load balancer and its Global public IP must be in a Global tier home region (`centralus`, `eastasia`, `eastus2`, `northeurope`, `southeastasia`, `uksouth`, `usgovvirginia`, `westeurope`, `westus`, `chinanorth2`). The module rejects any other region, such as `canadacentral`, when `lb_sku_tier = "Global"`. Regional load balancers can be in any region, including `canadacentral`.

> **Note:** the Global load balancer only sends traffic to a regional load balancer that is healthy. Each regional backend pool must contain healthy backend resources (VMs or NIC IP configurations that answer the regional `lb_probe`). This example creates the regional backend pools empty. Add backends with `enable_ni_association`, `network_interface_id_association` and `ip_configuration_name_association` before you expect traffic to flow, or the Global frontend will not route any connections.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_global_load_balancer"></a> [global\_load\_balancer](#module\_global\_load\_balancer) | ../.. | n/a |
| <a name="module_regional_load_balancer"></a> [regional\_load\_balancer](#module\_regional\_load\_balancer) | ../.. | n/a |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | terraform-az-modules/resource-group/azurerm | 1.0.4 |

## Resources

No resources.

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_global_load_balancer_id"></a> [global\_load\_balancer\_id](#output\_global\_load\_balancer\_id) | Id of the Global load balancer. |
| <a name="output_global_public_ip_address"></a> [global\_public\_ip\_address](#output\_global\_public\_ip\_address) | Global (anycast) public IP address of the cross-region load balancer. |
| <a name="output_regional_public_ip_addresses"></a> [regional\_public\_ip\_addresses](#output\_regional\_public\_ip\_addresses) | Public IP address of each regional load balancer, by region. |
<!-- END_TF_DOCS -->
