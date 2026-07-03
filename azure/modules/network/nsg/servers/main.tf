resource "azurerm_network_security_group" "servers" {
  name                = "nsg-${var.workload}-spoke-servers"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_subnet_network_security_group_association" "servers" {
  subnet_id                 = var.subnet_id
  network_security_group_id = azurerm_network_security_group.servers.id
}

### Inbound: Admin ###
resource "azurerm_network_security_rule" "allow_ssh_inbound" {
  name                        = "AllowSshRemoteInbound"
  description                 = "Allow inbound SSH traffic from allowed public IPs to the servers"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefixes     = var.allowed_admin_public_ips
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.servers.name
}

### Inbound: VPN ###
resource "azurerm_network_security_rule" "allow_icmp_inbound" {
  name                        = "AllowIcmpInbound"
  description                 = "Allow inbound ICMP traffic to the servers"
  priority                    = 150
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Icmp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefixes     = var.nsg_allow_vpn_ingress_address_prefixes
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.servers.name
}

resource "azurerm_network_security_rule" "allow_vpn_inbound" {
  name                        = "AllowVpnInbound"
  description                 = "Allow inbound VPN traffic from allowed VPN address prefixes to the servers"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = ["80", "443"]
  source_address_prefixes     = var.nsg_allow_vpn_ingress_address_prefixes
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.servers.name
}

### Outbound: VPN ###
resource "azurerm_network_security_rule" "allow_icmp_outbound" {
  name                         = "AllowIcmpOutbound"
  description                  = "Allow outbound ICMP traffic from the servers"
  priority                     = 250
  direction                    = "Outbound"
  access                       = "Allow"
  protocol                     = "Icmp"
  source_port_range            = "*"
  destination_port_range       = "*"
  source_address_prefix        = "VirtualNetwork"
  destination_address_prefixes = var.nsg_allow_vpn_egress_address_prefixes
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.servers.name
}

resource "azurerm_network_security_rule" "allow_vpn_outbound" {
  name                         = "AllowVpnOutbound"
  description                  = "Allow outbound VPN traffic from the servers to allowed VPN address prefixes"
  priority                     = 300
  direction                    = "Outbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_ranges      = ["80", "443"]
  source_address_prefix        = "VirtualNetwork"
  destination_address_prefixes = var.nsg_allow_vpn_egress_address_prefixes
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.servers.name
}
