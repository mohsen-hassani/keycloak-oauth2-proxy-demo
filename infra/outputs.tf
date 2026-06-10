output "server_public_ip" {
  description = "Static public IP — add an A record for mohsen-hassani.com pointing here"
  value       = module.server.public_ip
}

output "ssh_command" {
  description = "SSH into the server using the generated key"
  value       = "ssh -i ${module.server.private_key_path} ubuntu@${module.server.public_ip}"
}
