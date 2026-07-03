terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0.0"
    }
  }
}

locals {
  zones        = [1, 2, 3]
  primary_zone = local.zones[0]
}

module "resource_groups" {
  source   = "./modules/resource_groups"
  workload = var.workload
  location = var.location
}

module "monitoring" {
  source              = "./modules/monitoring"
  workload            = var.workload
  resource_group_name = module.resource_groups.troubleshoot
  location            = var.location
}

module "storage_troubleshoot" {
  source              = "./modules/storage"
  location            = var.location
  resource_group_name = module.resource_groups.troubleshoot
}

module "network" {
  source                   = "./modules/network"
  workload                 = var.workload
  resource_group_name      = module.resource_groups.network
  location                 = var.location
  allowed_admin_public_ips = var.allowed_admin_public_ips

  hub_vnet_address_space                  = var.hub_vnet_address_space
  hub_vnet_gateway_subnet_address_space   = var.hub_vnet_gateway_subnet_address_space
  spoke_vnet_address_space                = var.spoke_vnet_address_space
  spoke_vnet_servers_subnet_address_space = var.spoke_vnet_servers_subnet_address_space

  nsg_allow_vpn_ingress_address_prefixes = var.nsg_allow_vpn_ingress_address_prefixes
  nsg_allow_vpn_egress_address_prefixes  = var.nsg_allow_vpn_egress_address_prefixes

  # Flow Logs
  storage_account_id         = module.storage_troubleshoot.storage_account_id
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id
  log_analytics_id           = module.monitoring.log_analytics_id
}

### VPN Gateway ###
module "gateway" {
  source               = "./modules/vpn_gateway/gateway"
  workload             = var.workload
  resource_group_name  = module.resource_groups.network
  location             = var.location
  zones                = local.zones
  gateway_subnet_id    = module.network.gateway_subnet_id
  vgw_vpn_type         = var.vgw_vpn_type
  vgw_active_active    = var.vgw_active_active
  vgw_bgp_enabled      = var.vgw_bgp_enabled
  vgw_bgp_settings_asn = var.vgw_bgp_settings_asn
  vgw_sku              = var.vgw_sku
  vgw_generation       = var.vgw_generation

  vgw_bgp_route_translation_for_nat_enabled = var.vgw_bgp_route_translation_for_nat_enabled

  depends_on = [
    module.network
  ]
}

module "network_peering" {
  source              = "./modules/network/peering"
  resource_group_name = module.resource_groups.network
  hub_vnet_id         = module.network.hub_vnet_id
  hub_vnet_name       = module.network.hub_vnet_name
  spoke_vnet_id       = module.network.spoke_vnet_id
  spoke_vnet_name     = module.network.spoke_vnet_name

  depends_on = [
    module.gateway
  ]
}

module "routes" {
  source                  = "./modules/network/routes"
  workload                = var.workload
  resource_group_name     = module.resource_groups.network
  location                = var.location
  servers_subnet_id       = module.network.servers_subnet_id
  remote_nat_ingress_cidr = var.route_vpn_address_prefix

  depends_on = [
    module.gateway
  ]
}

module "gateway_nat_rules" {
  count                        = var.create_nat_rules ? 1 : 0
  source                       = "./modules/vpn_gateway/nat_rules"
  workload                     = var.workload
  resource_group_name          = module.resource_groups.network
  location                     = var.location
  vgw_id                       = module.gateway.vgw_id
  ingress_nat_external_mapping = var.vgw_nat_rule_ingress_external_mapping
  ingress_nat_internal_mapping = var.vgw_nat_rule_ingress_internal_mapping
  egress_nat_external_mapping  = var.vgw_nat_rule_egress_external_mapping
  egress_nat_internal_mapping  = var.vgw_nat_rule_egress_internal_mapping

  depends_on = [
    module.gateway
  ]
}

module "local_network_gateway" {
  count               = var.create_lgw ? 1 : 0
  source              = "./modules/vpn_gateway/local_network_gateway"
  workload            = var.workload
  resource_group_name = module.resource_groups.network
  location            = var.location
  lgw_gateway_address = var.lgw_gateway_address
  lgw_address_space   = var.lgw_address_space
}

module "vpn_connection" {
  count                      = var.create_vpn ? 1 : 0
  source                     = "./modules/vpn_gateway/connection"
  workload                   = var.workload
  resource_group_name        = module.resource_groups.network
  location                   = var.location
  virtual_network_gateway_id = module.gateway.vgw_id
  shared_key                 = var.vcn_shared_key
  bgp_enabled                = var.vcn_bgp_enabled
  local_network_gateway_id   = module.local_network_gateway[0].local_network_gateway_id
  egress_nat_rule_ids        = var.create_nat_rules ? module.gateway_nat_rules[0].egress_nat_rules : []
  ingress_nat_rule_ids       = var.create_nat_rules ? module.gateway_nat_rules[0].ingress_nat_rules : []

  depends_on = [
    module.gateway,
    module.local_network_gateway,
    module.gateway_nat_rules
  ]
}

module "diagnostic_settings" {
  source                     = "./modules/diagnostic_settings"
  log_analytics_workspace_id = module.monitoring.log_analytics_id
  vgw_id                     = module.gateway.vgw_id
}

module "private_dns" {
  source                = "./modules/dns"
  resource_group_name   = module.resource_groups.network
  spoke_vnet_id         = module.network.spoke_vnet_id
  aws_server_private_ip = var.aws_server_private_ip
}

module "linux_server" {
  source              = "./modules/virtual_machines/linux_server"
  location            = var.location
  resource_group_name = module.resource_groups.servers
  workload            = var.workload
  subnet_id           = module.network.servers_subnet_id
  zone                = local.primary_zone
  private_ip_address  = var.linux_server_private_ip_address
}
