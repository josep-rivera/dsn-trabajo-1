output "manager_public_ip" {
  description = "Manager node public IP"
  value       = aws_instance.manager.public_ip
}

output "worker_public_ips" {
  description = "Worker nodes public IPs"
  value       = aws_instance.worker[*].public_ip
}

output "frontend_url" {
  description = "TechRetail frontend"
  value       = "http://${aws_instance.manager.public_ip}"
}

output "visualizer_url" {
  description = "Docker Swarm visualizer"
  value       = "http://${aws_instance.manager.public_ip}:8080"
}

output "ssh_manager" {
  description = "SSH command to manager"
  value       = "ssh -i ../aws-keys/dsn-laboratorios.pem ec2-user@${aws_instance.manager.public_ip}"
}
