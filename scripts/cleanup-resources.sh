#!/bin/bash
# AWS Learning Lab - Daily Resource Cleanup Script
# Author: Oleksandr Strizhenko
# Description: Removes all learning resources to prevent unexpected charges

set -euo pipefail

echo "==============================================="
echo "🔧 AWS Learning Lab - Resource Cleanup"
echo "==============================================="
echo "Start time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Region: ${AWS_DEFAULT_REGION:-us-east-1}"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[!]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }
log_info() { echo -e "${BLUE}[i]${NC} $1"; }

# Check AWS CLI configuration
check_aws_cli() {
    log_info "Checking AWS CLI configuration..."
    if ! aws sts get-caller-identity > /dev/null 2>&1; then
        log_error "AWS CLI not configured properly."
        log_error "Run: aws configure"
        exit 1
    fi
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    log_success "AWS CLI configured for account: $account_id"
}

# Cleanup CloudFormation stacks
cleanup_cloudformation() {
    log_info "Cleaning up CloudFormation stacks..."
    
    local stacks=$(aws cloudformation list-stacks \
        --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE ROLLBACK_COMPLETE \
        --query "StackSummaries[?contains(StackName, 'learning') || 
                                   contains(StackName, 'Learning') || 
                                   contains(StackName, 'lab') ||
                                   contains(StackName, 'Lab') ||
                                   contains(StackName, 'test')].StackName" \
        --output text 2>/dev/null || echo "")
    
    if [[ -z "$stacks" ]]; then
        log_success "No CloudFormation stacks found for cleanup"
        return 0
    fi
    
    log_warning "Found stacks: $(echo $stacks | tr '\n' ' ')"
    
    for stack in $stacks; do
        log_info "Deleting stack: $stack"
        if aws cloudformation delete-stack --stack-name "$stack" 2>/dev/null; then
            log_success "Initiated deletion of stack: $stack"
        else
            log_warning "Failed to delete stack: $stack"
        fi
    done
    
    # Wait for deletions to complete
    for stack in $stacks; do
        log_info "Waiting for stack deletion: $stack"
        aws cloudformation wait stack-delete-complete --stack-name "$stack" 2>/dev/null || true
    done
    
    log_success "CloudFormation cleanup completed"
}

# Cleanup EC2 instances
cleanup_ec2() {
    log_info "Cleaning up EC2 instances..."
    
    # Find instances with learning tags
    local instance_ids=$(aws ec2 describe-instances \
        --filters "Name=instance-state-name,Values=running,stopped" \
                  "Name=tag:Project,Values=AWS-Learning-Lab" \
        --query "Reservations[].Instances[].InstanceId" \
        --output text 2>/dev/null || echo "")
    
    if [[ -z "$instance_ids" ]]; then
        # Also check for instances with learning in name
        instance_ids=$(aws ec2 describe-instances \
            --filters "Name=instance-state-name,Values=running,stopped" \
                      "Name=tag:Name,Values=*learning*,*Learning*,*lab*,*Lab*" \
            --query "Reservations[].Instances[].InstanceId" \
            --output text 2>/dev/null || echo "")
    fi
    
    if [[ -z "$instance_ids" ]]; then
        log_success "No EC2 instances found for cleanup"
        return 0
    fi
    
    log_warning "Found instances: $(echo $instance_ids | tr '\n' ' ')"
    
    # Terminate instances
    if aws ec2 terminate-instances --instance-ids $instance_ids 2>/dev/null; then
        log_success "Terminated instances"
        
        # Wait for termination
        for instance in $instance_ids; do
            aws ec2 wait instance-terminated --instance-ids "$instance" 2>/dev/null || true
        done
    else
        log_warning "Failed to terminate some instances"
    fi
    
    log_success "EC2 cleanup completed"
}

# Cleanup S3 buckets
cleanup_s3() {
    log_info "Cleaning up S3 buckets..."
    
    local buckets=$(aws s3api list-buckets \
        --query "Buckets[?contains(Name, 'learning') || 
                            contains(Name, 'aws-learning') ||
                            contains(Name, 'student') ||
                            contains(Name, 'strizhenko')].Name" \
        --output text 2>/dev/null || echo "")
    
    if [[ -z "$buckets" ]]; then
        log_success "No S3 buckets found for cleanup"
        return 0
    fi
    
    for bucket in $buckets; do
        log_warning "Processing bucket: $bucket"
        
        # Empty bucket first
        if aws s3 rm "s3://$bucket" --recursive --quiet 2>/dev/null; then
            log_success "Emptied bucket: $bucket"
        fi
        
        # Delete bucket
        if aws s3 rb "s3://$bucket" --force 2>/dev/null; then
            log_success "Deleted bucket: $bucket"
        else
            log_warning "Could not delete bucket: $bucket (may not be empty)"
        fi
    done
    
    log_success "S3 cleanup completed"
}

# Cleanup Lambda functions
cleanup_lambda() {
    log_info "Cleaning up Lambda functions..."
    
    local functions=$(aws lambda list-functions \
        --query "Functions[?contains(FunctionName, 'learning') || 
                                contains(FunctionName, 'test') ||
                                contains(FunctionName, 'Learning')].FunctionName" \
        --output text 2>/dev/null || echo "")
    
    if [[ -z "$functions" ]]; then
        log_success "No Lambda functions found for cleanup"
        return 0
    fi
    
    for function in $functions; do
        log_warning "Deleting Lambda function: $function"
        if aws lambda delete-function --function-name "$function" 2>/dev/null; then
            log_success "Deleted Lambda function: $function"
        fi
    done
    
    log_success "Lambda cleanup completed"
}

# Cleanup IAM resources (only specific learning roles)
cleanup_iam() {
    log_info "Checking IAM resources..."
    
    # List roles with learning in name
    local roles=$(aws iam list-roles \
        --query "Roles[?contains(RoleName, 'learning') || 
                           contains(RoleName, 'Learning') ||
                           contains(RoleName, 'Lab')].RoleName" \
        --output text 2>/dev/null || echo "")
    
    for role in $roles; do
        log_warning "Found IAM role: $role"
        # Note: We don't delete IAM roles automatically as they might be in use
        # Just log them for manual review
    done
    
    if [[ -n "$roles" ]]; then
        log_info "IAM roles for manual review: $roles"
    fi
    
    log_success "IAM check completed"
}

# Generate cleanup report
generate_report() {
    local report_file="cleanup-report-$(date +%Y%m%d-%H%M%S).txt"
    
    cat > "$report_file" << REPORT_EOF
AWS Learning Lab Cleanup Report
================================
Date: $(date)
Account: $(aws sts get-caller-identity --query Account --output text 2>/dev/null || echo "Unknown")
Region: ${AWS_DEFAULT_REGION:-us-east-1}

Summary:
- CloudFormation stacks removed
- EC2 instances terminated
- S3 buckets emptied and deleted
- Lambda functions deleted
- IAM resources reviewed

Cleanup completed successfully!

Next Steps:
1. Check AWS Cost Explorer for any remaining charges
2. Verify all resources are deleted in AWS Console
3. Monitor billing alerts

Note: This script runs daily via GitHub Actions
REPORT_EOF
    
    log_success "Cleanup report saved to: $report_file"
    cat "$report_file"
}

# Main function
main() {
    echo ""
    log_info "Starting AWS Learning Lab cleanup process..."
    echo ""
    
    # Check prerequisites
    check_aws_cli
    
    # Perform cleanups
    cleanup_cloudformation
    cleanup_ec2
    cleanup_s3
    cleanup_lambda
    cleanup_iam
    
    # Final report
    echo ""
    log_info "Generating cleanup report..."
    generate_report
    
    echo ""
    echo "==============================================="
    log_success "✅ AWS Learning Lab cleanup completed successfully!"
    echo "==============================================="
    echo ""
}

# Run main function
main "$@"
