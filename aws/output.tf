output "ssm_start_session_command_private_server_host" {
  value = "aws ssm start-session --target ${module.server.instance_id}"
}

output "fortigate_wan_public_ip" {
  value = module.firewall.wan_public_ip
}

output "fortigate_instance_id" {
  value = module.firewall.instance_id
}
