#!/bin/bash

set -e 

# Variables

REGION="us-east-1" 
GROUP_NAME="automation-sg" 
DESCRIPTION="Security group for automation project" 
TAG="AutomationLab"

echo "Fetching default VPC..."

VPC_ID=$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query 'Vpcs[0].VpcId' --output text --region $REGION)

echo 'Using VPC: $VPC_ID'

# Create security group

echo 'Creating security group'

echo "Creating security group..."

SG_ID=$(aws ec2 create-security-group --group-name $GROUP_NAME --description "$DESCRIPTION" --vpc-id $VPC_ID --query 'GroupId' --output text --region $REGION)

echo "Security Group Created: $SG_ID"

#Tagging security group 

aws ec2 create-tags --resources $SG_ID --tags Key=Project,Value=$TAG --region $REGION

echo "Security group tagged."


echo "Allowing SSH access..."

aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 22 --cidr 0.0.0.0/0 --region $REGION

echo "Allowing HTTP access..."

aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 80 --cidr 0.0.0.0/0 --region $REGION


# DONE

echo "SECURITY GROUP CREATED SUCCESSFULLY"

echo "Security Group ID : $SG_ID"
