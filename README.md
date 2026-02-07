# AWS Free Tier Learning Lab 🚀

[![GitHub last commit](https://img.shields.io/github/last-commit/strizhenko/aws-free-tier-learning-lab)](https://github.com/strizhenko/aws-free-tier-learning-lab/commits/main)
[![GitHub repo size](https://img.shields.io/github/repo-size/strizhenko/aws-free-tier-learning-lab)](https://github.com/strizhenko/aws-free-tier-learning-lab)
[![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/strizhenko/aws-free-tier-learning-lab/infra-cleanup.yml)](https://github.com/strizhenko/aws-free-tier-learning-lab/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![AWS Free Tier](https://img.shields.io/badge/AWS-Free%20Tier-FF9900)](https://aws.amazon.com/free/)
[![Infrastructure as Code](https://img.shields.io/badge/Infrastructure%20as%20Code-CloudFormation%20%7C%20Terraform-blue)]()
[![Python](https://img.shields.io/badge/Python-3.9%2B-blue)](https://python.org)
[![Bash](https://img.shields.io/badge/Shell-Bash-green)]()

A comprehensive 30-day hands-on learning journey through AWS services using only the Free Tier. All infrastructure is deployed with security best practices and cost optimization in mind.

## 📋 Project Overview

This repository serves as a **complete AWS engineer portfolio project** demonstrating practical skills gained through systematic, hands-on learning. All architectures are implemented using Infrastructure as Code (IaC) and follow production-grade standards while staying within AWS Free Tier limits.

### 🎯 Project Goals
- Gain practical experience with core AWS services
- Master Infrastructure as Code principles
- Learn cost management and security best practices
- Build a public portfolio to showcase AWS skills
- Prepare for AWS Cloud Practitioner certification

## 🏗️ Featured Architectures

### 1. **Basic Web Server Stack**
EC2 + VPC + Security Groups + Auto Configuration

text
**Components:**
- Amazon Linux 2 on t2.micro (Free Tier eligible)
- Custom VPC with public subnets
- Security Groups with minimal access rules
- Automatic setup via User Data scripts

### 2. **Serverless API**
API Gateway + Lambda + DynamoDB + CloudWatch

text
**Components:**
- RESTful API with API Gateway
- Python Lambda functions
- DynamoDB tables with Global Secondary Indexes
- Comprehensive monitoring via CloudWatch

### 3. **Full Web Application**
S3 + CloudFront + RDS + Route 53

text
**Components:**
- Static website hosting on S3
- Content delivery via CloudFront
- Managed database with RDS (PostgreSQL/MySQL)
- Automated backups and snapshots

## 🚀 Quick Start

### Prerequisites
- [AWS Account](https://aws.amazon.com/) with Free Tier access
- [AWS CLI](https://aws.amazon.com/cli/) installed and configured
- [Git](https://git-scm.com/) for repository cloning

### Infrastructure Deployment

```bash
# 1. Clone the repository
git clone https://github.com/strizhenko/aws-free-tier-learning-lab.git
cd aws-free-tier-learning-lab

# 2. Create an EC2 key pair (one-time setup)
aws ec2 create-key-pair \
  --key-name aws-learning-key \
  --key-type rsa \
  --query 'KeyMaterial' \
  --output text > aws-learning-key.pem
chmod 400 aws-learning-key.pem

# 3. Deploy the basic infrastructure
aws cloudformation deploy \
  --template-file infrastructure/cloudformation/basic-vpc-ec2.yml \
  --stack-name learning-lab-basic \
  --parameter-overrides KeyName=aws-learning-key \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# 4. Get deployment outputs
aws cloudformation describe-stacks \
  --stack-name learning-lab-basic \
  --query 'Stacks[0].Outputs' \
  --output table
📁 Project Structure
text
aws-free-tier-learning-lab/
├── .github/workflows/           # CI/CD pipelines
│   └── infra-cleanup.yml        # Daily resource cleanup automation
├── docs/                        # Documentation
│   ├── daily-progress-log.md    # 30-day learning journal
│   └── aws-free-tier-guide.md   # Free Tier best practices
├── infrastructure/              # Infrastructure as Code
│   ├── cloudformation/          # AWS CloudFormation templates
│   │   ├── basic-vpc-ec2.yml    # Basic VPC + EC2 stack
│   │   ├── web-app-stack.yml    # Complete web application
│   │   └── serverless-api.yml   # Serverless API stack
│   └── terraform/               # Terraform configurations
│       ├── main.tf              # Main Terraform configuration
│       ├── variables.tf         # Input variables
│       └── outputs.tf           # Output values
├── src/                         # Application source code
│   ├── lambda-functions/        # AWS Lambda functions
│   │   ├── hello-world/         # Simple Lambda function (Node.js)
│   │   └── dynamodb-writer/     # Lambda with DynamoDB integration (Python)
│   └── static-website/          # Static website for S3 hosting
│       ├── index.html           # Main HTML page
│       ├── style.css            # CSS styles
│       └── js/app.js            # JavaScript functionality
├── scripts/                     # Automation and utility scripts
│   ├── cleanup-resources.sh     # Comprehensive AWS resource cleanup
│   ├── billing-alert-setup.sh   # Cost monitoring and alert setup
│   └── ec2-setup.sh             # EC2 instance automation
├── architecture-diagrams/       # System architecture diagrams
└── screenshots/                 # AWS Console screenshots
🛠️ Skills & Technologies Demonstrated
AWS Services
Compute: EC2, Lambda, Auto Scaling

Storage: S3, EBS, EFS

Database: RDS, DynamoDB

Networking: VPC, CloudFront, API Gateway, Route 53

Management: CloudFormation, CloudWatch, IAM, Systems Manager

Security: Security Groups, IAM Policies, KMS

Infrastructure as Code
AWS CloudFormation: Template development, nested stacks, custom resources

Terraform: Module-based architecture, state management

Best Practices: Version control, parameterization, validation, documentation

Automation & DevOps
Bash Scripting: Resource management, backup automation, monitoring

CI/CD: GitHub Actions workflows, automated testing

Monitoring: CloudWatch Alarms, Dashboards, Log Insights

Configuration Management: User Data scripts, Systems Manager

Security & Compliance
IAM Best Practices: Least privilege, role-based access, MFA

Network Security: Security Groups, NACLs, VPC design

Cost Optimization: Budgets, alerts, Free Tier management

Compliance: Resource tagging, audit trails, access logging

📊 Learning Journey
📅 Daily Progress Log
Detailed journal tracking daily tasks, completed exercises, and skills acquired.

🆓 Free Tier Guide
Comprehensive guide to working within AWS Free Tier limits:

Free Tier quotas and limitations

Cost optimization strategies

Monitoring and alerting setup

Automated resource cleanup

30-Day Learning Plan:
Week 1: IAM, VPC, EC2, Security Fundamentals

Week 2: S3, EBS, RDS, Storage Solutions

Week 3: Lambda, API Gateway, DynamoDB, Serverless Architecture

Week 4: CloudFormation, Terraform, CI/CD, Final Project

🔧 Automation Features
Daily Resource Cleanup
Automated cleanup system via GitHub Actions prevents unexpected charges:

yaml
# .github/workflows/infra-cleanup.yml
name: Daily Infrastructure Cleanup
on:
  schedule:
    - cron: '0 23 * * *'  # Runs daily at 23:00 UTC
  workflow_dispatch:       # Manual trigger available
The scripts/cleanup-resources.sh script automatically:

Deletes CloudFormation stacks with "learning" tags

Stops and terminates EC2 instances

Empties and deletes S3 buckets

Removes Lambda functions

Generates cleanup reports

Cost Monitoring Setup
bash
# Configure billing alerts
./scripts/billing-alert-setup.sh
This script creates:

CloudWatch Alarms for $1, $5, and $10 thresholds

SNS notifications to your email

Monthly budgets with alerts at 80% usage

EC2 Automation
bash
# Automated EC2 instance setup
./scripts/ec2-setup.sh
Features:

Automatic key pair creation

Security group configuration

Instance provisioning with User Data

Auto-shutdown scheduling for cost savings

🎯 Skills Demonstration
What This Project Demonstrates to Employers:
Practical Experience with real AWS services and architectures

Understanding of Best Practices in security, cost optimization, and reliability

Automation Skills through Infrastructure as Code and scripting

Documentation and Communication abilities

Responsible Cloud Management with cost control and cleanup automation

Key Achievements:
✅ Complete Free Tier compliance ($0 spent)

✅ 100% Infrastructure as Code

✅ Automated CI/CD pipeline

✅ Professional documentation

✅ Production-ready architecture patterns

📈 Development Roadmap
Phase 1: Foundations (Weeks 1-2) ✅
IAM & Security Best Practices

VPC Networking Fundamentals

EC2 Instance Management

S3 & Storage Solutions

Basic Monitoring with CloudWatch

Phase 2: Advanced Services (Weeks 3-4) 🔄
Serverless Architecture (Lambda, API Gateway)

Database Solutions (RDS, DynamoDB)

Content Delivery (CloudFront)

Infrastructure as Code (CloudFormation, Terraform)

Automated Deployment Pipelines

Phase 3: Production Readiness (Future) 📅
Multi-region Deployment Strategies

Disaster Recovery Implementation

Security Compliance Frameworks

Performance Optimization

Advanced Monitoring and Alerting

🤝 How to Use This Project
For Learning:
Fork or clone this repository

Follow the 30-day plan in docs/daily-progress-log.md

Complete the hands-on exercises

Customize and extend the code for your needs

For Portfolio:
Showcase specific architectures relevant to job requirements

Demonstrate understanding through code explanations

Highlight automation and cost optimization skills

Use as a talking point in technical interviews

For Interviews:
Example Question: "Tell me about your AWS experience"

Response: Demonstrate this project, explain architectures, show code implementations

Key Points: Emphasize practical experience, best practices, and cost management

🐛 Issue Reporting & Contributions
Found a bug or have a suggestion?

Check existing issues

Create a new issue with detailed description

Or submit a Pull Request with your improvements

Contribution Guidelines:
Follow existing code structure and patterns

Add tests for new functionality

Update relevant documentation

Use meaningful commit messages

Ensure all changes work within Free Tier limits

📚 Learning Resources
Official AWS Documentation:
AWS Free Tier

AWS Well-Architected Framework

AWS Cloud Practitioner Essentials

AWS Skill Builder

Recommended Courses & Certifications:
AWS Certified Cloud Practitioner

AWS Certified Solutions Architect - Associate

A Cloud Guru (Paid platform with excellent AWS content)

FreeCodeCamp AWS Courses

Community Resources:
AWS Developers Slack

r/aws on Reddit

AWS User Groups

Stack Overflow AWS Tag

👤 Author
Oleksandr Strizhenko - AWS Cloud Enthusiast & DevOps Learner

https://img.shields.io/badge/GitHub-@strizhenko-181717?style=flat&logo=github
https://img.shields.io/badge/LinkedIn-Oleksandr%2520Strizhenko-0077B5?style=flat&logo=linkedin
https://img.shields.io/badge/Email-contact%2540example.com-D14836?style=flat&logo=gmail
https://img.shields.io/badge/Twitter-@yourhandle-1DA1F2?style=flat&logo=twitter

About Me:
🔭 Currently learning AWS Cloud & DevOps technologies

🌱 Following a 30-day AWS Free Tier learning journey

👯 Looking to collaborate on cloud automation projects

💬 Ask me about AWS, Linux, automation, and cloud infrastructure

📫 How to reach me: GitHub Issues or email

⚡ Fun fact: I believe in learning by doing and sharing knowledge through open source

📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

⭐ Supporting the Project
If this project helped you in your AWS learning journey, please give it a star on GitHub! ⭐

https://api.star-history.com/svg?repos=strizhenko/aws-free-tier-learning-lab&type=Date

How to Contribute:
⭐ Star the repository

🍴 Fork the project

🐛 Report bugs or suggest features

📖 Improve documentation

🔧 Submit Pull Requests

Disclaimer: This project is for educational purposes only. The author is not responsible for any AWS charges incurred. Always monitor your AWS usage and stay within Free Tier limits. Implement proper cost controls and use billing alerts as shown in this project.
