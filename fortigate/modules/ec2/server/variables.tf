variable "ami" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "volume_size" {
  type = number
}

variable "private_ip" {
  type = string
}

variable "remote_vpn_workload_cidr" {
  type = string
}
