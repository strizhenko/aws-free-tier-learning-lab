#!/bin/bash
# AWS Resource Cleanup Script
# Автор: [Ваше Имя]

set -e

echo "🔍 Starting AWS Learning Lab cleanup..."
echo "========================================"

# Удаляем CloudFormation стеки
STACKS=$(aws cloudformation list-stacks \
  --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
  --query "StackSummaries[?contains(StackName, 'learning') || contains(StackName, 'Learning')].StackName" \
  --output text 2>/dev/null || true)

if [ -n "$STACKS" ]; then
  echo "Found CloudFormation stacks: $STACKS"
  for stack in $STACKS; do
    echo "Deleting stack: $stack"
    aws cloudformation delete-stack --stack-name "$stack" || true
  done
else
  echo "No stacks found for cleanup"
fi

# Останавливаем EC2 инстансы
INSTANCES=$(aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
            "Name=tag:Project,Values=AWS-Learning-Lab" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text 2>/dev/null || true)

if [ -n "$INSTANCES" ]; then
  echo "Stopping EC2 instances: $INSTANCES"
  aws ec2 stop-instances --instance-ids $INSTANCES 2>/dev/null || true
fi

echo "✅ Cleanup completed at $(date)"
