### General ###
subscription_id          = ""
location                 = "brazilsouth"
workload                 = "litware"
allowed_admin_public_ips = [""]

### Virtual Network ###
hub_vnet_address_space                  = ["10.0.0.0/8"]
hub_vnet_gateway_subnet_address_space   = ["10.249.249.0/27"]
spoke_vnet_address_space                = ["192.168.0.0/16"]
spoke_vnet_servers_subnet_address_space = ["192.168.100.0/24"]

# Network Security Group (NSG) Rules
nsg_allow_vpn_ingress_address_prefixes = ["172.16.200.0/24"]
nsg_allow_vpn_egress_address_prefixes  = ["172.16.200.0/24"]

# Routes
route_vpn_address_prefix = "172.16.200.0/24"

### VPN Gateway ###
vgw_vpn_type                              = "RouteBased"
vgw_active_active                         = false
vgw_bgp_enabled                           = false
vgw_bgp_settings_asn                      = 65515
vgw_sku                                   = "VpnGw2AZ"
vgw_generation                            = "Generation2"
vgw_bgp_route_translation_for_nat_enabled = false

# NAT Rules
create_nat_rules                      = false
vgw_nat_rule_egress_internal_mapping  = ""
vgw_nat_rule_egress_external_mapping  = ""
vgw_nat_rule_ingress_internal_mapping = ""
vgw_nat_rule_ingress_external_mapping = ""

# Local Network Gateway
create_lgw          = false
lgw_gateway_address = "56.126.89.234"
lgw_address_space   = ["172.16.200.0/24"]

# Local Gateway Connection
create_vpn      = false
vcn_shared_key  = ""
vcn_bgp_enabled = false

### Private DNS Zone ###
aws_server_private_ip = "172.16.200.20"

### Virtual Machines ###
linux_server_private_ip_address = "192.168.100.10"
