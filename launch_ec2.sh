#!/bin/bash

set -euo pipefail

# -----------------------------
# Install AWS CLI if not present
# -----------------------------
install_awscli() {
    echo "AWS CLI not found. Installing AWS CLI v2..."

    sudo apt-get update
    sudo apt-get install -y unzip curl

    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"

    unzip -q awscliv2.zip

    sudo ./aws/install

    rm -rf aws awscliv2.zip

    echo "AWS CLI installed successfully."

    aws --version
}

# -----------------------------
# Check AWS CLI
# -----------------------------
check_awscli() {
    if ! command -v aws &>/dev/null; then
        install_awscli
    else
        echo "AWS CLI already installed."
        aws --version
    fi
}

# -----------------------------
# Check AWS Credentials
# -----------------------------
check_aws_credentials() {

    if ! aws sts get-caller-identity >/dev/null 2>&1; then

        echo
        echo "AWS CLI is not configured."
        echo "Run:"
        echo "aws configure"
        echo
        exit 1
    fi

    echo "AWS credentials verified."
}

# -----------------------------
# Wait until instance is running
# -----------------------------
wait_for_instance() {

    local INSTANCE_ID=$1

    echo "Waiting for instance to enter RUNNING state..."

    aws ec2 wait instance-running \
        --instance-ids "$INSTANCE_ID"

    echo "Instance is running."
}

# -----------------------------
# Create EC2 Instance
# -----------------------------
create_instance() {

    echo "Creating EC2 Instance..."

    INSTANCE_ID=$(aws ec2 run-instances \
        --image-id "$AMI_ID" \
        --instance-type "$INSTANCE_TYPE" \
        --key-name "$KEY_NAME" \
        --subnet-id "$SUBNET_ID" \
        --security-group-ids "$SECURITY_GROUP_ID" \
        --associate-public-ip-address \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
        --query "Instances[0].InstanceId" \
        --output text)

    echo
    echo "Instance Created Successfully"
    echo "Instance ID : $INSTANCE_ID"
    echo

    wait_for_instance "$INSTANCE_ID"
}

# -----------------------------
# Get Public IP
# -----------------------------
get_instance_details() {

    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids "$INSTANCE_ID" \
        --query "Reservations[0].Instances[0].PublicIpAddress" \
        --output text)

    PUBLIC_DNS=$(aws ec2 describe-instances \
        --instance-ids "$INSTANCE_ID" \
        --query "Reservations[0].Instances[0].PublicDnsName" \
        --output text)

    echo
    echo "-------------------------------------"
    echo "EC2 Instance Details"
    echo "-------------------------------------"
    echo "Instance ID : $INSTANCE_ID"
    echo "Public IP   : $PUBLIC_IP"
    echo "Public DNS  : $PUBLIC_DNS"
    echo "-------------------------------------"
    echo

    echo "Connect using SSH:"
    echo

    echo "ssh -i ${KEY_NAME}.pem ubuntu@$PUBLIC_IP"

    echo
}

# -----------------------------
# Main Program
# -----------------------------

echo "========================================"
echo " AWS EC2 Instance Automation Script"
echo "========================================"

check_awscli

check_aws_credentials

# -----------------------------------
# CHANGE THESE VALUES
# -----------------------------------

AMI_ID="ami-0b6d9d3d33ba97d99"

INSTANCE_TYPE="t2.micro"

KEY_NAME="vedantAWS"

SUBNET_ID="subnet-070a67eb361d2b536"

SECURITY_GROUP_ID="sg-09fedadfa87876e5f"

INSTANCE_NAME="Shell-Script-EC2-Demo"

# -----------------------------------

create_instance

get_instance_details

echo "Done."
