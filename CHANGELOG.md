
## [Unreleased]
### :sparkles: New Features
- feat: Global (cross-region) load balancer support in the existing module. New input `lb_sku_tier` (`Regional` default, `Global`) sets the tier on the load balancer and its public IPs; new input `global_backend_frontend_ip_configuration_ids` adds regional load balancer frontends to the Global backend pool (`azurerm_lb_backend_address_pool_address`). Global rules have no probe; Global inputs are validated (public Standard frontend, Tcp/Udp rules, no probes, NAT rules, NIC association or edge zone). New optional rule inputs `lb_rule_tcp_reset_enabled` and `lb_rule_load_distribution`. New outputs `azurerm_lb_sku_tier`, `azurerm_lb_frontend_ip_configuration_ids`, `azurerm_lb_backend_address_pool_address_ids`, `azurerm_lb_rule_ids`. New example `examples/global` and mock-provider tests `tests/global.tftest.hcl`.
- feat: a Global load balancer's `location` is validated against the Global tier home regions (centralus, eastasia, eastus2, northeurope, southeastasia, uksouth, usgovvirginia, westeurope, westus, chinanorth2); other regions such as `canadacentral` are rejected at plan. Regional load balancers are not affected.

### :bug: Bug Fixes
- fix: Global load balancing rules failed with `GlobalLoadBalancerCannotSpecifyIdleTimeout` because `azurerm_lb_rule` always sends an idle timeout. Global rules are now set on the load balancer with `azapi_update_resource` (new required provider `Azure/azapi >= 2.0`) without idle timeout, probe or outbound SNAT. Regional rules are unchanged (`azurerm_lb_rule`).
- fix: a load balancing rule with no `lb_probe` no longer fails at plan; it is created without a probe.
- fix: `idle_timeout_in_minutes` is validated: 4 to 30 when public IPs are created (Azure public IP limit), 4 to 100 for an internal load balancer.

## [v4.1.0] - 2026-10-13
### :sparkles: New Features
- [`a88f3cc`](https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/commit/a88f3ccc8a867ad22dc73f7b3b837d8e51360a01) - zones on internal frontends, tagged load balancer, optional probe request path *(PR [#42](https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/pull/42) by [@clouddrove-ci](https://github.com/clouddrove-ci))*


## [1.0.1] - 2026-01-06
### :bug: Bug Fixes
- [`4eec656`](https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/commit/4eec656d40a3fe4df9496aa68b0d0e849c4cb512) - updated automerge.yml, terraform-diff.yml *(PR [#4](https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/pull/4) by [@ashekhawat-cd](https://github.com/ashekhawat-cd))*

[1.0.1]: https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/compare/1.0.0...1.0.1
[v4.1.0]: https://github.com/terraform-az-modules/terraform-azurerm-load-balancer/compare/v4.0.0...v4.1.0
