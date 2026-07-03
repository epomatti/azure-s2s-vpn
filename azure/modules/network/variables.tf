variable "workload" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "allowed_admin_public_ips" {
  type = list(string)
}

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

### Network Security Group (NSG) Rules
variable "nsg_allow_vpn_ingress_address_prefixes" {
  type = list(string)
}

variable "nsg_allow_vpn_egress_address_prefixes" {
  type = list(string)
}

### Flow Logs
variable "storage_account_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "log_analytics_id" {
  type = string
}
