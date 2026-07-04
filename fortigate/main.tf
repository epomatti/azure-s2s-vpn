terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
    fortios = {
      source  = "fortinetdev/fortios"
      version = ">= 1.25.0"
    }
  }
}

resource "fortios_vpnipsec_phase1interface" "azure" {
  name         = "azure"
  interface    = "port1"
  nattraversal = "disable"
  ike_version  = "2"
  keylife      = 28800
  peertype     = "any"
  proposal     = "aes256-sha256"
  dhgrp        = "14"
  remote_gw    = var.azure_vpn_gateway_ip
  psksecret    = var.psksecret
}

resource "fortios_vpnipsec_phase2interface" "azure" {
  name           = "azure"
  phase1name     = fortios_vpnipsec_phase1interface.azure.name
  proposal       = "aes256-sha256"
  pfs            = "enable"
  dhgrp          = "14"
  keylifeseconds = 27000
  src_subnet     = "0.0.0.0 0.0.0.0"
  dst_subnet     = "0.0.0.0 0.0.0.0"
}

resource "fortios_firewall_address" "azure_network" {
  name                 = "AzureNetwork"
  associated_interface = fortios_vpnipsec_phase1interface.azure.name
  type                 = "ipmask"
  subnet               = var.address_network_subnet
}

resource "fortios_firewall_policy" "to_azure_vpn" {
  name        = "ToAzureVPN"
  action      = "accept"
  schedule    = "always"
  nat         = "disable"
  session_ttl = 0

  srcintf {
    name = "port2"
  }

  dstintf {
    name = fortios_vpnipsec_phase1interface.azure.name
  }
  srcaddr {
    name = "all"
  }

  dstaddr {
    name = fortios_firewall_address.azure_network.name
  }

  service {
    name = "ALL"
  }
}

resource "fortios_firewall_policy" "from_azure_vpn" {
  name        = "FromAzureVPN"
  action      = "accept"
  schedule    = "always"
  session_ttl = 0

  srcintf {
    name = fortios_vpnipsec_phase1interface.azure.name
  }
  dstintf {
    name = "port2"
  }

  srcaddr {
    name = fortios_firewall_address.azure_network.name
  }
  dstaddr {
    name = "all"
  }

  service {
    name = "ALL"
  }

  nat = "disable"
}

resource "fortios_router_static" "azure_vpn_route" {
  dst      = var.static_route
  device   = fortios_vpnipsec_phase1interface.azure.name
  # gateway  = "0.0.0.0"
  distance = 2
  status   = "enable"
}
