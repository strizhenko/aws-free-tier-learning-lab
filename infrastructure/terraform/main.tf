terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # This will be configured based on environment
    # Example: bucket = "aws-learning-lab-terraform-state"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = "AWS-Learning-Lab"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "https://github.com/strizhenko/aws-free-tier-learning-lab"
    }
  }
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  name               = "learning-lab"
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  region             = var.aws_region
}

# EC2 Instance Module
module "ec2_instance" {
  source = "./modules/ec2"

  name          = "learning-web-server"
  environment   = var.environment
  instance_type = var.instance_type
  key_name      = var.key_name
  vpc_id        = module.vpc.vpc_id
  subnet_id     = module.vpc.public_subnet_id
  ami_id        = var.ami_id
}

# S3 Bucket Module
module "s3_bucket" {
  source = "./modules/s3"

  name        = "learning-static-website"
  environment = var.environment
  bucket_name = "aws-learning-lab-static-${var.environment}-${data.aws_caller_identity.current.account_id}"
}

# Lambda Function Module
module "lambda_function" {
  source = "./modules/lambda"

  function_name = "learning-hello-world"
  environment   = var.environment
  runtime       = "python3.9"
  handler       = "index.handler"
  source_code   = "../../src/lambda-functions/hello-world/"
}

# Data Sources
data "aws_caller_identity" "current" {}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "instance_public_ip" {
  description = "EC2 instance public IP"
  value       = module.ec2_instance.public_ip
}

output "website_url" {
  description = "S3 static website URL"
  value       = module.s3_bucket.website_url
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = module.lambda_function.function_arn
}

output "account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}
