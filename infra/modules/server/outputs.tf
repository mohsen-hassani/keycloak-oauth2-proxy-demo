output "public_ip" {
  description = "Elastic (static) public IP of the server"
  value       = aws_eip.server.public_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.server.id
}

output "private_key_path" {
  description = "Local path to the generated SSH private key (.pem)"
  value       = local_sensitive_file.private_key.filename
}
