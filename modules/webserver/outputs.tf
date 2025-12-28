output "instance_id" {
  description = "Instance ID"
  value       = aws_instance.server.id
}

output "public_ip" {
  description = "Public IP address"
  value       = aws_instance.server.public_ip
}

output "private_ip" {
  description = "Private IP address"
  value       = aws_instance.server.private_ip
}