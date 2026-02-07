# 🆓 AWS Free Tier Guide for Learning Lab

## 📊 Free Tier Limits Overview

### Always Free (12 Months)
These services have free tiers for 12 months from account creation:

| Service | Free Tier Limit | Notes |
|---------|----------------|-------|
| **EC2** | 750 hours/month of t2.micro or t3.micro | Linux/Windows, 1 instance running full month |
| **S3** | 5 GB standard storage | +20k GET & 2k PUT requests |
| **RDS** | 750 hours/month of db.t3.micro | 20 GB storage, single-AZ |
| **Lambda** | 1M requests/month | 400,000 GB-seconds compute |
| **CloudFront** | 1 TB data transfer out | 10M HTTP/HTTPS requests |
| **API Gateway** | 1M REST API calls/month | 12 months free |
| **DynamoDB** | 25 GB storage | Always free (beyond 12 months) |

### Always Free (Beyond 12 Months)
| Service | Free Tier Limit |
|---------|----------------|
| **Lambda** | 1M requests/month |
| **DynamoDB** | 25 GB storage |
| **SNS** | 1M publishes, 100M deliveries |
| **SQS** | 1M requests |
| **CloudWatch** | 10 metrics, 5 GB log data |

## ⚠️ Critical Cost Warnings

### Services NOT in Free Tier (Can Incur Charges):
1. **NAT Gateway** - $0.045/hour + data processing
2. **AWS Glue** - $0.44/DPU-hour
3. **AWS Data Transfer** between regions
4. **Elastic Load Balancer** - ~$16/month
5. **RDS Storage beyond 20GB**
6. **EBS volumes beyond 30GB**

### Common Cost Traps:
- **Leaving instances running overnight**
- **Forgetting to stop RDS instances**
- **Using wrong instance types**
- **Data transfer between regions**
- **Not using auto-scaling/auto-stop**

## 🔧 Best Practices for Free Tier Learning

### 1. Resource Tagging
```bash
# Always tag resources for easy identification
aws ec2 create-tags --resources i-1234567890abcdef0 \
  --tags Key=Project,Value=AWS-Learning-Lab \
         Key=Environment,Value=learning \
         Key=AutoStop,Value=true
2. Auto-Stop Script
Create a script to automatically stop resources:

bash
#!/bin/bash
# Stop all learning resources at night
aws ec2 stop-instances --instance-ids $(aws ec2 describe-instances \
  --filters "Name=tag:AutoStop,Values=true" \
            "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text)
3. Monitoring Setup
bash
# Create billing alarm
aws cloudwatch put-metric-alarm \
  --alarm-name "Billing-Alert-$5" \
  --metric-name "EstimatedCharges" \
  --namespace "AWS/Billing" \
  --threshold 5.0 \
  --comparison-operator "GreaterThanThreshold"
📋 Daily Checklist
Morning (Start Learning Session):
Start EC2 instances if needed

Check billing dashboard

Verify resource limits

During Session:
Use only Free Tier eligible services

Work in us-east-1 region

Document all created resources

Evening (End Learning Session):
Stop all EC2 instances

Stop RDS instances

Empty S3 buckets if not needed

Run cleanup script

Check billing one last time

🚨 Emergency Cost Control
If you see unexpected charges:

Immediate Actions:

bash
# Stop ALL instances
aws ec2 stop-instances --instance-ids $(aws ec2 describe-instances --query "Reservations[].Instances[].InstanceId" --output text)

# Delete ALL resources
./scripts/cleanup-resources.sh --emergency
Contact AWS Support:

Explain it's a learning account

Request credit for accidental charges

Ask for Free Tier guidance

Prevent Future Issues:

Set up IAM User with limited permissions

Use Service Control Policies (SCPs)

Enable AWS Organizations for better control

📈 Tracking Your Usage
Monitor These Metrics:
EC2 Hours Used: Check in Cost Explorer

S3 Storage: Use S3 metrics

Data Transfer: Monitor in CloudWatch

Lambda Invocations: View in Lambda console

Useful Commands:
bash
# Check Free Tier usage
aws cloudwatch get-metric-statistics \
  --namespace "AWS/Billing" \
  --metric-name "EstimatedCharges" \
  --start-time $(date -d "-1 day" +%Y-%m-%dT%H:%M:%SZ) \
  --end-time $(date +%Y-%m-%dT%H:%M:%SZ) \
  --period 3600 \
  --statistics Maximum

# List all resources
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=Project,Values=AWS-Learning-Lab
🎯 Success Tips
Start Simple: Begin with EC2 + S3

Use Infrastructure as Code: CloudFormation/Terraform

Automate Cleanup: GitHub Actions daily

Document Everything: Update README daily

Learn in Phases: Week 1: EC2, Week 2: Databases, etc.

🔗 Useful Resources
AWS Free Tier Page

Free Tier Calculator

Cost Explorer

AWS Trusted Advisor

Remember: If you're not using it, delete it! 🗑️
