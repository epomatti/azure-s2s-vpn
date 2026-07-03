terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source                 = "./modules/vpc"
  aws_region             = var.aws_region
  workload               = var.workload
  vpc_cidr               = var.vpc_cidr
  vpc_priv_subnet_cidr   = var.vpc_priv_subnet_cidr
  vpc_public_subnet_cidr = var.vpc_public_subnet_cidr
}

module "cloudwatch" {
  source   = "./modules/cloudwatch"
  workload = var.workload
}

module "iam_flow_log" {
  source   = "./modules/iam/flow_log"
  workload = var.workload
}

module "flow_log" {
  source        = "./modules/flow_log"
  workload      = var.workload
  vpc_id        = module.vpc.vpc_id
  vpc_arn       = module.vpc.vpc_arn
  log_group_arn = module.cloudwatch.log_group_arn
  iam_role_arn  = module.iam_flow_log.iam_role_arn

  depends_on = [module.iam_flow_log, module.cloudwatch]
}

module "firewall" {
  source            = "./modules/ec2/firewall"
  vpc_id            = module.vpc.vpc_id
  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id
  ami               = var.ec2_firewall_ami
  instance_type     = var.ec2_firewall_instance_type
  volume_size       = var.ec2_firewall_volume_size
}

module "server" {
  source                   = "./modules/ec2/server"
  vpc_id                   = module.vpc.vpc_id
  subnet_id                = module.vpc.private_subnet_id
  ami                      = var.ec2_server_ami
  instance_type            = var.ec2_server_instance_type
  volume_size              = var.ec2_server_volume_size
  private_ip               = var.ec2_server_private_ip
  remote_vpn_workload_cidr = var.remote_vpn_workload_cidr

  # Wait for the NAT Gateway
  depends_on = [module.vpc]
}

### Remote Routes ###
resource "aws_route" "r1" {
  route_table_id         = module.vpc.private_route_table_id
  destination_cidr_block = var.remote_vpn_workload_cidr
  network_interface_id   = module.firewall.private_network_interface_id
}

#### Route53 ###
module "route53" {
  source                  = "./modules/route53"
  vpc_id                  = module.vpc.vpc_id
  azure_server_private_ip = var.azure_server_private_ip
}
