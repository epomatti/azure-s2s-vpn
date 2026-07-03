### General
aws_region = "sa-east-1"
workload   = "contoso"

### VPC
vpc_cidr                 = "172.16.0.0/16"
vpc_public_subnet_cidr   = "172.16.249.0/24"
vpc_priv_subnet_cidr     = "172.16.200.0/24"
remote_vpn_workload_cidr = "192.168.100.0/24"

### Firewall
ec2_firewall_ami           = "ami-01726ecc6b3510449"
ec2_firewall_instance_type = "t4g.medium"
ec2_firewall_volume_size   = 40

### Server
ec2_server_ami           = "ami-007afe6af8adb148f"
ec2_server_instance_type = "t4g.micro"
ec2_server_volume_size   = 8
ec2_server_private_ip    = "172.16.200.20"

### Route53
azure_server_private_ip = "192.168.100.10"
