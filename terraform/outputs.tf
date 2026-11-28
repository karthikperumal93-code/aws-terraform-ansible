output "public_ip" {
  description = "Public IP of the web server"
  value       = aws_instance.web.public_ip
}

output "ssh_command" {
  description = "Command to connect over SSH"
  value       = "ssh -i ~/.ssh/tf-flask-key ubuntu@${aws_instance.web.public_ip}"
}

output "app_url" {
  description = "URL of the app once Ansible has deployed it"
  value       = "http://${aws_instance.web.public_ip}"
}