output "ssm_start_session_command_server_host" {
  value = "aws ssm start-session --target ${module.server.instance_id}"
}

# output "firewall_wan_public_ip" {
#   value = module.firewall.wan_public_ip
# }


output "server_host_private_ip" {
  value = module.server.private_ip
}
