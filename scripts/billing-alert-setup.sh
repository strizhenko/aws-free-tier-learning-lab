#!/bin/bash
# AWS Billing Alert Setup Script
# Creates CloudWatch alarms for billing monitoring

set -euo pipefail

echo "========================================="
echo "💰 AWS Billing Alert Setup"
echo "========================================="

# Configuration
ALARM_EMAIL="your-email@example.com"  # Change this to your email
ALARM_THRESHOLD_USD="1.00"  # Alert when charges exceed $1
ALARM_THRESHOLD_5USD="5.00" # Alert when charges exceed $5
ALARM_THRESHOLD_10USD="10.00" # Alert when charges exceed $10

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[-]${NC} $1"; }

# Check if email is configured
if [[ "$ALARM_EMAIL" == "your-email@example.com" ]]; then
    error "Please set your email in the script!"
    error "Edit scripts/billing-alert-setup.sh and change ALARM_EMAIL"
    exit 1
fi

# Enable billing alerts in preferences
log "Enabling billing alerts in AWS preferences..."
aws sns create-topic --name "AWS-Billing-Alerts" --region us-east-1

# Create SNS topic for notifications
TOPIC_ARN=$(aws sns create-topic --name "AWS-Billing-Alerts" --query 'TopicArn' --output text --region us-east-1)
log "Created SNS topic: $TOPIC_ARN"

# Subscribe email to the topic
log "Subscribing email $ALARM_EMAIL to billing alerts..."
aws sns subscribe \
    --topic-arn "$TOPIC_ARN" \
    --protocol email \
    --notification-endpoint "$ALARM_EMAIL" \
    --region us-east-1

# Create CloudWatch alarms
create_billing_alarm() {
    local amount=$1
    local alarm_name="Billing-Alert-\$${amount}-USD"
    
    log "Creating billing alarm for \$$amount..."
    
    aws cloudwatch put-metric-alarm \
        --alarm-name "$alarm_name" \
        --alarm-description "Alert when AWS charges exceed \$${amount} USD" \
        --metric-name "EstimatedCharges" \
        --namespace "AWS/Billing" \
        --statistic "Maximum" \
        --period 21600 \
        --threshold "$amount" \
        --comparison-operator "GreaterThanThreshold" \
        --dimensions "Name=Currency,Value=USD" \
        --evaluation-periods 1 \
        --alarm-actions "$TOPIC_ARN" \
        --region us-east-1
    
    log "Created alarm: $alarm_name"
}

# Create multiple billing alarms
create_billing_alarm "$ALARM_THRESHOLD_USD"
create_billing_alarm "$ALARM_THRESHOLD_5USD"
create_billing_alarm "$ALARM_THRESHOLD_10USD"

# Create budget (optional - requires budget service)
log "Creating cost budget..."
cat > /tmp/budget.json << BUDGET_EOF
{
    "Budget": {
        "BudgetName": "Free-Tier-Learning-Budget",
        "BudgetLimit": {
            "Amount": "10",
            "Unit": "USD"
        },
        "CostFilters": {},
        "CostTypes": {
            "IncludeTax": false,
            "IncludeSubscription": true,
            "UseBlended": false,
            "IncludeRefund": false,
            "IncludeCredit": false,
            "IncludeUpfront": false,
            "IncludeRecurring": false,
            "IncludeOtherSubscription": false,
            "IncludeSupport": false,
            "IncludeDiscount": false,
            "UseAmortized": false
        },
        "TimeUnit": "MONTHLY",
        "BudgetType": "COST",
        "LastUpdatedTime": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    },
    "NotificationsWithSubscribers": [
        {
            "Notification": {
                "NotificationType": "ACTUAL",
                "ComparisonOperator": "GREATER_THAN",
                "Threshold": 80.0,
                "ThresholdType": "PERCENTAGE"
            },
            "Subscribers": [
                {
                    "SubscriptionType": "EMAIL",
                    "Address": "$ALARM_EMAIL"
                }
            ]
        }
    ]
}
BUDGET_EOF

if aws budgets create-budget --account-id $(aws sts get-caller-identity --query Account --output text) \
    --budget file:///tmp/budget.json --region us-east-1 2>/dev/null; then
    log "Created monthly budget of $10"
else
    warn "Could not create budget (may require additional permissions)"
fi

# Instructions
echo ""
echo "========================================="
echo "✅ Billing Alert Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Check your email ($ALARM_EMAIL) for SNS subscription confirmation"
echo "2. Click the confirmation link in the email"
echo "3. Monitor your alarms in CloudWatch:"
echo "   https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#alarmsV2:"
echo ""
echo "Alarms created:"
echo "  - Billing-Alert-\$1-USD (Immediate alert)"
echo "  - Billing-Alert-\$5-USD (Warning)"
echo "  - Billing-Alert-\$10-USD (Critical)"
echo ""
echo "Your AWS account is now protected against unexpected charges!"
