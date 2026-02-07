#!/bin/bash
# EC2 Instance Setup Script for AWS Learning Lab
# Automates common EC2 setup tasks

set -euo pipefail

echo "========================================="
echo "🖥️  EC2 Instance Setup Script"
echo "========================================="

# Configuration
INSTANCE_TYPE="t2.micro"
KEY_NAME="aws-learning-key"
SECURITY_GROUP_NAME="learning-lab-sg"
IMAGE_ID="ami-0c55b159cbfafe1f0"  # Amazon Linux 2 in us-east-1
REGION="us-east-1"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $1"; }
info() { echo -e "${BLUE}[i]${NC} $1"; }

# Check if key pair exists, create if not
create_key_pair() {
    log "Checking for key pair: $KEY_NAME..."
    
    if ! aws ec2 describe-key-pairs --key-names "$KEY_NAME" --region "$REGION" 2>/dev/null; then
        log "Creating new key pair: $KEY_NAME"
        aws ec2 create-key-pair \
            --key-name "$KEY_NAME" \
            --key-type rsa \
            --key-format pem \
            --query 'KeyMaterial' \
            --output text \
            --region "$REGION" > "${KEY_NAME}.pem"
        
        chmod 400 "${KEY_NAME}.pem"
        log "Key pair saved to: ${KEY_NAME}.pem"
        info "⚠️  IMPORTANT: Save this key file securely! You won't be able to download it again."
    else
        log "Key pair already exists: $KEY_NAME"
    fi
}

# Create security group
create_security_group() {
    log "Creating security group: $SECURITY_GROUP_NAME"
    
    # Get default VPC ID
    VPC_ID=$(aws ec2 describe-vpcs \
        --filters "Name=is-default,Values=true" \
        --query "Vpcs[0].VpcId" \
        --output text \
        --region "$REGION")
    
    # Create security group
    SG_ID=$(aws ec2 create-security-group \
        --group-name "$SECURITY_GROUP_NAME" \
        --description "Security group for AWS Learning Lab" \
        --vpc-id "$VPC_ID" \
        --region "$REGION" \
        --query 'GroupId' \
        --output text)
    
    log "Created security group ID: $SG_ID"
    
    # Add inbound rules
    log "Adding inbound rules to security group..."
    
    # SSH access (from any IP - for learning purposes)
    aws ec2 authorize-security-group-ingress \
        --group-id "$SG_ID" \
        --protocol tcp \
        --port 22 \
        --cidr 0.0.0.0/0 \
        --region "$REGION"
    
    # HTTP access
    aws ec2 authorize-security-group-ingress \
        --group-id "$SG_ID" \
        --protocol tcp \
        --port 80 \
        --cidr 0.0.0.0/0 \
        --region "$REGION"
    
    # HTTPS access
    aws ec2 authorize-security-group-ingress \
        --group-id "$SG_ID" \
        --protocol tcp \
        --port 443 \
        --cidr 0.0.0.0/0 \
        --region "$REGION"
    
    log "Security group rules configured"
}

# Launch EC2 instance
launch_instance() {
    log "Launching EC2 instance..."
    
    # User data script for instance initialization
    USER_DATA=$(cat << 'USERDATA_EOF'
#!/bin/bash
# Instance initialization script
echo "Starting instance setup at $(date)"

# Update system
yum update -y

# Install common utilities
yum install -y \
    nginx \
    python3 \
    git \
    htop \
    ncdu \
    telnet \
    wget \
    curl \
    unzip \
    jq

# Configure nginx
systemctl start nginx
systemctl enable nginx

# Create info page
cat > /usr/share/nginx/html/index.html << 'HTML_EOF'
<!DOCTYPE html>
<html>
<head>
    <title>AWS Learning Lab - EC2 Instance</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
        .header { background: #232f3e; color: white; padding: 20px; border-radius: 5px; }
        .info { background: #f1f1f1; padding: 15px; border-radius: 5px; margin: 20px 0; }
        .success { color: #2ecc71; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🚀 AWS Learning Lab</h1>
        <p>EC2 Instance Successfully Configured</p>
    </div>
    
    <div class="info">
        <h2>Instance Information</h2>
        <p><strong>Hostname:</strong> $(hostname)</p>
        <p><strong>Instance ID:</strong> $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>
        <p><strong>Region:</strong> $(curl -s http://169.254.169.254/latest/meta-data/placement/region)</p>
        <p><strong>IP Address:</strong> $(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)</p>
        <p><strong>Setup Time:</strong> $(date)</p>
    </div>
    
    <div class="info">
        <h2>Installed Software</h2>
        <ul>
            <li>Nginx Web Server</li>
            <li>Python 3</li>
            <li>Git</li>
            <li>Monitoring Tools (htop, ncdu)</li>
            <li>Network Utilities</li>
        </ul>
    </div>
    
    <div class="info">
        <h2>Learning Resources</h2>
        <p>This instance is part of the AWS Learning Lab project.</p>
        <p>GitHub Repository: <a href="https://github.com/strizhenko/aws-free-tier-learning-lab">aws-free-tier-learning-lab</a></p>
    </div>
    
    <p class="success">✅ Instance setup completed successfully!</p>
</body>
</html>
HTML_EOF

# Create instance metadata endpoint
cat > /usr/share/nginx/html/instance-info.json << JSON_EOF
{
    "instance_id": "$(curl -s http://169.254.169.254/latest/meta-data/instance-id)",
    "hostname": "$(hostname)",
    "region": "$(curl -s http://169.254.169.254/latest/meta-data/placement/region)",
    "public_ip": "$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)",
    "setup_time": "$(date)",
    "project": "AWS Learning Lab",
    "github": "https://github.com/strizhenko/aws-free-tier-learning-lab"
}
JSON_EOF

# Configure automatic shutdown at night (to save costs)
cat > /etc/cron.d/auto-shutdown << CRON_EOF
# Auto-shutdown instance at 11 PM UTC (for cost saving)
0 23 * * * root shutdown -h now
CRON_EOF

echo "Instance setup completed at $(date)"
echo "Instance information available at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/instance-info.json"
USERDATA_EOF
)
    
    # Base64 encode user data
    USER_DATA_BASE64=$(echo "$USER_DATA" | base64)
    
    # Launch instance
    INSTANCE_ID=$(aws ec2 run-instances \
        --image-id "$IMAGE_ID" \
        --instance-type "$INSTANCE_TYPE" \
        --key-name "$KEY_NAME" \
        --security-group-ids "$SG_ID" \
        --user-data "$USER_DATA_BASE64" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=AWS-Learning-Lab},{Key=Project,Value=AWS-Learning-Lab},{Key=AutoStop,Value=true}]" \
        --region "$REGION" \
        --query 'Instances[0].InstanceId' \
        --output text)
    
    log "Instance launched with ID: $INSTANCE_ID"
    
    # Wait for instance to be running
    log "Waiting for instance to be in running state..."
    aws ec2 wait instance-running \
        --instance-ids "$INSTANCE_ID" \
        --region "$REGION"
    
    # Get public IP
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids "$INSTANCE_ID" \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text \
        --region "$REGION")
    
    log "Instance is now running!"
    echo ""
    echo "========================================="
    echo "✅ EC2 Instance Setup Complete!"
    echo "========================================="
    echo ""
    echo "Instance Details:"
    echo "  Instance ID: $INSTANCE_ID"
    echo "  Public IP:   $PUBLIC_IP"
    echo "  SSH Access:  ssh -i ${KEY_NAME}.pem ec2-user@$PUBLIC_IP"
    echo "  Web Server:  http://$PUBLIC_IP"
    echo "  Info JSON:   http://$PUBLIC_IP/instance-info.json"
    echo ""
    echo "This instance will automatically shut down at 11 PM UTC"
    echo "to prevent unnecessary charges."
    echo ""
    echo "To stop the instance manually:"
    echo "  aws ec2 stop-instances --instance-ids $INSTANCE_ID --region $REGION"
    echo ""
}

# Main execution
main() {
    log "Starting EC2 setup in region: $REGION"
    echo ""
    
    create_key_pair
    echo ""
    
    create_security_group
    echo ""
    
    launch_instance
}

# Run main function
main "$@"
