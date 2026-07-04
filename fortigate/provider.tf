provider "fortios" {
  hostname = "${var.fortigate_hostname}:${var.fortigate_admin_port}"
  token    = var.token
  insecure = true
}

provider "aws" {
  region = var.aws_region
}
