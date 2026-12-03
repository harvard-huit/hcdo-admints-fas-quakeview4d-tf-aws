output "instance_id" {
  description = "EC2 instance ID."
  value       = module.ec2.id
}

output "instance_arn" {
  description = "EC2 instance ARN."
  value       = module.ec2.arn
}

output "instance_private_ip" {
  description = "Private IP of the EC2 instance."
  value       = module.ec2.private_ip
}

output "instance_private_dns" {
  description = "Private DNS name of the EC2 instance."
  value       = module.ec2.private_dns
}

output "instance_availability_zone" {
  description = "Availability zone of the EC2 instance."
  value       = module.ec2.availability_zone
}

output "alb_arn" {
  description = "ARN of the public ALB."
  value       = module.alb.arn
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB. Point the domain CNAME here."
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "Hosted zone ID of the ALB (for alias records)."
  value       = module.alb.zone_id
}

output "domain_name" {
  description = "Public FQDN for the application."
  value       = var.domain_name
}

output "alb_security_group_id" {
  description = "Security group ID of the ALB."
  value       = module.alb_sg.sg.id
}

output "ec2_security_group_id" {
  description = "Security group ID of the EC2 instance."
  value       = module.ec2_sg.sg.id
}
