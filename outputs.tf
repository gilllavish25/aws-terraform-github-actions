output "vpc_id" {
  description = "ID of the project VPC."
  value       = module.networking.vpc_id
}

output "ec2_instance_id" {
  description = "ID of the web server EC2 instance."
  value       = module.compute.instance_id
}

output "elastic_ip" {
  description = "Public Elastic IP address of the web server."
  value       = module.compute.elastic_ip
}

output "application_url" {
  description = "HTTP URL of the custom landing page."
  value       = "http://${module.compute.elastic_ip}"
}

output "s3_bucket_name" {
  description = "Name of the encrypted, versioned application bucket."
  value       = aws_s3_bucket.application.bucket
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets."
  value       = module.networking.public_subnet_ids
}

output "iam_role_name" {
  description = "IAM role attached to the EC2 instance profile."
  value       = module.compute.iam_role_name
}

output "security_group_id" {
  description = "Web server security group ID."
  value       = module.networking.web_security_group_id
}
