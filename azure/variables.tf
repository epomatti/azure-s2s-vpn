### General ###
variable "subscription_id" {
  type = string
}

variable "location" {
  type = string
}

variable "workload" {
  type = string
}

variable "allowed_admin_public_ips" {
  type = list(string)
}

### VPN Gateway ###
variable "vgw_vpn_type" {
  type = string
}

variable "vgw_active_active" {
  type = bool
}

variable "vgw_bgp_enabled" {
  type = bool
}

variable "vgw_bgp_settings_asn" {
  type = number
}

variable "vgw_generation" {
  type = string
}

variable "vgw_sku" {
  type = string
}

variable "vgw_bgp_route_translation_for_nat_enabled" {
  type = bool
}

### Virtual Network ###
variable "hub_vnet_address_space" {
  type = list(string)
}
variable "hub_vnet_gateway_subnet_address_space" {
  type = list(string)
}

variable "spoke_vnet_address_space" {
  type = list(string)
}

variable "spoke_vnet_servers_subnet_address_space" {
  type = list(string)
}

# Network Security Group (NSG) Rules
variable "nsg_allow_vpn_ingress_address_prefixes" {
  type = list(string)
}

variable "nsg_allow_vpn_egress_address_prefixes" {
  type = list(string)
}

# Routes
variable "route_vpn_address_prefix" {
  type = string
}

### VPN NAT ###
variable "create_nat_rules" {
  type = bool
}

variable "vgw_nat_rule_egress_internal_mapping" {
  type = string
}

variable "vgw_nat_rule_egress_external_mapping" {
  type = string
}

variable "vgw_nat_rule_ingress_internal_mapping" {
  type = string
}

variable "vgw_nat_rule_ingress_external_mapping" {
  type = string
}

### Local Network Gateway ###
variable "create_lgw" {
  type = bool
}

variable "lgw_gateway_address" {
  type = string
}

variable "lgw_address_space" {
  type = list(string)
}

variable "create_vpn" {
  type = bool
}

variable "vcn_shared_key" {
  type      = string
  sensitive = false
}

variable "vcn_bgp_enabled" {
  type = bool
}

### Private DNS Zone ###
variable "aws_server_private_ip" {
  type = string
}

### Virtual Machines ###
variable "linux_server_private_ip_address" {
  type = string
}
