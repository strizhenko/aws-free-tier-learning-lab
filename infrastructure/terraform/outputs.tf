output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "ec2_instance_id" {
  description = "The ID of the EC2 instance"
  value       = module.ec2_instance.instance_id
}

output "ec2_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = module.ec2_instance.public_ip
}

output "ec2_public_dns" {
  description = "The public DNS name of the EC2 instance"
  value       = module.ec2_instance.public_dns
}

output "s3_bucket_name" {
  description = "The name of the S3 bucket"
  value       = module.s3_bucket.bucket_name
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket"
  value       = module.s3_bucket.bucket_arn
}

output "s3_website_url" {
  description = "The website endpoint for the S3 bucket"
  value       = module.s3_bucket.website_url
}

output "lambda_function_name" {
  description = "The name of the Lambda function"
  value       = module.lambda_function.function_name
}

output "lambda_function_arn" {
  description = "The ARN of the Lambda function"
  value       = module.lambda_function.function_arn
}

output "lambda_invoke_arn" {
  description = "The invoke ARN of the Lambda function"
  value       = module.lambda_function.invoke_arn
}

output "security_group_id" {
  description = "The ID of the security group"
  value       = module.ec2_instance.security_group_id
}

output "account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "current_region" {
  description = "Current AWS region"
  value       = var.aws_region
}

output "ssh_connection_command" {
  description = "SSH connection command for the EC2 instance"
  value       = "ssh -i ${var.key_name}.pem ec2-user@${module.ec2_instance.public_ip}"
}

output "website_access_url" {
  description = "URL to access the website"
  value       = "http://${module.ec2_instance.public_ip}"
}

output "infrastructure_summary" {
  description = "Summary of deployed infrastructure"
  value = <<SUMMARY
AWS Learning Lab Infrastructure Summary:
=======================================
Environment: ${var.environment}
Region: ${var.aws_region}
Account ID: ${data.aws_caller_identity.current.account_id}

Resources Deployed:
- VPC: ${module.vpc.vpc_id}
- EC2 Instance: ${module.ec2_instance.instance_id}
- Public IP: ${module.ec2_instance.public_ip}
- S3 Bucket: ${module.s3_bucket.bucket_name}
- Lambda Function: ${module.lambda_function.function_name}

Access URLs:
- Website: http://${module.ec2_instance.public_ip}
- SSH: ssh -i ${var.key_name}.pem ec2-user@${module.ec2_instance.public_ip}

Terraform State: Managed in S3 backend
SUMMARY
}
