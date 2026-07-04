variable "aws_region" {
  type = string
}

variable "token" {
  type = string
}

variable "azure_vpn_gateway_ip" {
  type = string
}

variable "psksecret" {
  type      = string
  sensitive = true
}

variable "fortigate_hostname" {
  type = string
}

variable "fortigate_admin_port" {
  type = number
}

variable "address_network_subnet" {
  type = string
}

variable "static_route" {
  type = string
}
