## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| allocation\_method | Defines the allocation method for this IP address. Possible values are Static or Dynamic. | `string` | `""` | no |
| create | Used when creating the Resource Group. | `string` | `"60m"` | no |
| custom\_name | Override default naming convention | `string` | `null` | no |
| ddos\_protection\_mode | (Optional) The DDoS protection mode of the public IP. Possible values are `Disabled`, `Enabled`, and `VirtualNetworkInherited`. Defaults to `VirtualNetworkInherited`. | `string` | `"VirtualNetworkInherited"` | no |
| delete | Used when deleting the Resource Group. | `string` | `"60m"` | no |
| deployment\_mode | Specifies how the infrastructure/resource is deployed | `string` | `"terraform"` | no |
| domain\_name\_label | Label for the Domain Name. Will be used to make up the FQDN. If a domain name label is specified, an A DNS record is created for the public IP in the Microsoft Azure DNS system. | `string` | `null` | no |
| edge\_zone | (Optional) Specifies the Edge Zone within the Azure Region where this Public IP and Load Balancer should exist. Changing this forces new resources to be created. | `string` | `null` | no |
| enable\_ni\_association | Enable or disable Network Interface Association with Load Balancer Backend Pool | `bool` | `false` | no |
| enabled | Set to false to prevent the module from creating any resources. | `bool` | `true` | no |
| environment | Environment (e.g. `prod`, `dev`, `staging`). | `string` | `null` | no |
| extra\_tags | Variable to pass extra tags. | `map(string)` | `null` | no |
| floating\_ip\_enabled | Enable or disable floating IP for load balancer to preserve original destination IP address | `bool` | `false` | no |
| frontend\_ip\_configurations | Configuration for frontend IPs of the Load Balancer. | <pre>list(object({<br>    name                          = string<br>    private_ip_address            = optional(string)<br>    private_ip_address_allocation = string<br>    private_ip_address_version    = optional(string)<br>    subnet_id                     = optional(string)<br>    zones                         = optional(list(string))<br>  }))</pre> | <pre>[<br>  {<br>    "name": "mypublicIP",<br>    "private_ip_address_allocation": "Dynamic",<br>    "subnet_id": null<br>  }<br>]</pre> | no |
| global\_backend\_frontend\_ip\_configuration\_ids | Global only: frontend IP configuration ids of the public Standard regional load balancers to add to the backend pool, as name => id. The keys must be known at plan time. The backend port of each Global rule must match the frontend port of a rule on the regional load balancers. | `map(string)` | `{}` | no |
| idle\_timeout\_in\_minutes | TCP idle timeout in minutes, used by the public IPs and the Regional load balancing rules. Must be between 4 and 30 when public IPs are created (`public_ip_enabled = true`, so always for a Global load balancer), because Azure public IPs accept 4 to 30. An internal load balancer (no public IP) accepts 4 to 100 on its rules. Global load balancing rules have no idle timeout (Azure rejects it), so for a Global load balancer this sets the Global public IP only. | `number` | `10` | no |
| ip\_configuration\_name\_association | (Required) Ip Configuration name for Network Interface Association with Load Balancer. | `list(string)` | `[]` | no |
| ip\_count | Number of Public IP Addresses to create. | `number` | `0` | no |
| ip\_version | The IP Version to use, IPv6 or IPv4. | `string` | `""` | no |
| is\_enable\_backend\_pool | Backend Pool Configuration for the Load Balancer. | `bool` | `false` | no |
| label\_order | The order of labels used to construct resource names or tags. If not specified, defaults to ['name', 'environment', 'location']. | `list(string)` | <pre>[<br>  "name",<br>  "environment",<br>  "location"<br>]</pre> | no |
| lb\_port | Protocols to be used for lb rules. Format as [frontend\_port, protocol, backend\_port] | `map(any)` | `{}` | no |
| lb\_probe | (Optional) Protocols to be used for lb health probes. Format as [protocol, port, request\_path] | `map(any)` | `{}` | no |
| lb\_probe\_interval | Interval in seconds the load balancer health probe rule does a check | `number` | `5` | no |
| lb\_probe\_unhealthy\_threshold | Number of times the load balancer health probe has an unsuccessful attempt before considering the endpoint unhealthy. | `number` | `2` | no |
| lb\_rule\_load\_distribution | (Optional) Session persistence of the rules: `Default` (5-tuple), `SourceIP` (2-tuple) or `SourceIPProtocol` (3-tuple). Applies to Regional and Global rules. null keeps the provider default (`Default`). | `string` | `null` | no |
| lb\_rule\_tcp\_reset\_enabled | (Optional) Send a bidirectional TCP reset when a rule's idle timeout expires. Applies to Regional and Global rules. null keeps the provider default (false). | `bool` | `null` | no |
| lb\_sku | (Optional) The SKU of the Azure Load Balancer. Accepted values are Basic and Standard. | `string` | `"Standard"` | no |
| lb\_sku\_tier | SKU tier of the load balancer and its public IPs. Possible values are `Regional` and `Global`. Defaults to `Regional`.<br><br>- `Regional`: the standard load balancer (public or internal) with NIC backends, health probes and NAT rules.<br>- `Global`: a cross-region load balancer. Its backends are the frontends of public Standard regional load balancers<br>  (`global_backend_frontend_ip_configuration_ids`). It needs `lb_sku = "Standard"`, `sku = "Standard"`, `public_ip_enabled = true`<br>  and `is_enable_backend_pool = true`, and `location` must be a Global tier home region: `centralus`, `eastasia`, `eastus2`, `northeurope`, `southeastasia`, `uksouth`, `usgovvirginia`, `westeurope`, `westus`, `chinanorth2`.<br>  Other regions (for example `canadacentral`) are rejected. Health probes, NAT rules, NIC association, internal frontends and<br>  edge zones are not supported.<br>  A regional load balancer can't be upgraded to Global: changing this value recreates the load balancer. | `string` | `"Regional"` | no |
| location | Azure region of the load balancer and its public IPs, for example `canadacentral`. A Regional load balancer can use any region; a Global load balancer must use a Global tier home region (see `lb_sku_tier`). Changing this forces new resources to be created. | `string` | `null` | no |
| managedby | ManagedBy, eg 'terraform-az-modules'. | `string` | `"terraform-az-modules"` | no |
| name | Name  (e.g. `app` or `cluster`). | `string` | `null` | no |
| nat\_protocol | (Required) The protocol of Load Balancer's NAT rule. | `string` | `"Tcp"` | no |
| network\_interface\_id\_association | (Required) Network Interface id for Network Interface Association with Load Balancer. | `list(string)` | `[]` | no |
| public\_ip\_enabled | Whether public IP is enabled. | `bool` | `false` | no |
| public\_ip\_prefix\_id | If specified then public IP address allocated will be provided from the public IP prefix resource. | `string` | `null` | no |
| read | Used when retrieving the Resource Group. | `string` | `"5m"` | no |
| remote\_port | Protocols to be used for remote vm access. [protocol, backend\_port].  Frontend port will be automatically generated starting at 50000 and in the output. | `map(any)` | `{}` | no |
| repository | Terraform current module repo | `string` | `"https://github.com/terraform-az-modules/terraform-azure-vnet"` | no |
| resource\_group\_name | A container that holds related resources for an Azure solution | `string` | `""` | no |
| resource\_position\_prefix | Controls the placement of the resource type keyword (e.g., "vnet", "ddospp") in the resource name.<br><br>- If true, the keyword is prepended: "vnet-core-dev".<br>- If false, the keyword is appended: "core-dev-vnet".<br><br>This helps maintain naming consistency based on organizational preferences. | `bool` | `true` | no |
| reverse\_fqdn | A fully qualified domain name that resolves to this public IP address. If the reverseFqdn is specified, then a PTR DNS record is created pointing from the IP address in the in-addr.arpa domain to the reverse FQDN. | `string` | `""` | no |
| sku | The SKU of the Public IP. Accepted values are Basic and Standard. Defaults to Basic. | `string` | `"Standard"` | no |
| update | Used when updating the Resource Group. | `string` | `"60m"` | no |
| zones | A collection containing the availability zone to allocate the Public IP in. | `list(any)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| azurerm\_lb\_backend\_address\_pool\_address\_ids | Global only: map of backend address name => id (the regional load balancer frontends in the backend pool). |
| azurerm\_lb\_backend\_address\_pool\_id | the id for the azurerm\_lb\_backend\_address\_pool resource |
| azurerm\_lb\_frontend\_ip\_configuration | the frontend\_ip\_configuration for the azurerm\_lb resource |
| azurerm\_lb\_frontend\_ip\_configuration\_ids | Map of frontend IP configuration name => id. A regional public load balancer's id is the backend address of a Global load balancer. |
| azurerm\_lb\_id | the id for the azurerm\_lb resource |
| azurerm\_lb\_ip\_address | The Public IP address for the Load Balancer |
| azurerm\_lb\_nat\_rule\_ids | the ids for the azurerm\_lb\_nat\_rule resources |
| azurerm\_lb\_probe\_ids | the ids for the azurerm\_lb\_probe resources |
| azurerm\_lb\_rule\_ids | the ids of the load balancing rules (Regional: azurerm\_lb\_rule; Global: set on the load balancer through azapi\_update\_resource) |
| azurerm\_lb\_sku\_tier | The SKU tier of the load balancer: Regional or Global. |
| azurerm\_public\_ip\_id | the id for the azurerm\_lb\_public\_ip resource |

