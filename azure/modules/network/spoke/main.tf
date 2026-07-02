resource "azurerm_virtual_network" "default" {
  name                = "vnet-${var.workload}-spoke"
  address_space       = var.address_space
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_subnet" "servers" {
  name                 = "servers"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.default.name
  address_prefixes     = var.servers_subnet_address_space
}
