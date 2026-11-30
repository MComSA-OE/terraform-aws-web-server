output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IP address of the web server"
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "URL of the website"
  value       = "http://${aws_instance.web.public_dns}"
}

output "ssm_connect_command" {
  description = "Command that opens a shell on the server through AWS Systems Manager"
  value       = "aws ssm start-session --target ${aws_instance.web.id} --region ${var.aws_region}"
}
