output "instance_hostname" {
  description = "Private DNS name of the EC2 instance."
  value       = aws_instance.node-test-project.private_dns
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = aws_instance.node-test-project.public_ip
}

output "instance_ami" {
  description = "AMI ID of the EC2 instance."
  value       = aws_instance.node-test-project.ami
}

output "instance_arn" {
  description = "ARN of the EC2 instance."
  value       = aws_instance.node-test-project.arn
}

output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.node-test-project.id
}