#!/bin/bash

set -e 

KEY_NAME='automation_key'
INSTANCE_TYPE="t3.micro"
REGION='us-east-1'
TAG='Automation_lab'

#Get latest linux 2 ami 

AMI_ID="ami-0c02fb55956c7d316"

echo 'Using AMI: $AMI_ID'

#Creating ec2 key pair

aws ec2 create-key-pair --key-name $KEY_NAME --query 'KeyMaterial' --output text --region $REGION > ${KEY_NAME}.pem

chmod 400 ${KEY_NAME}.pem

echo 'Key pair created: ${KEY_NAME}.pem'

echo "Launching EC2 instance..."

INSTANCE_ID=$(aws ec2 run-instances --image-id $AMI_ID --instance-type $INSTANCE_TYPE --key-name $KEY_NAME --tag-specifications 'ResourceType=instance,Tags=[{Key=Project,Value=AutomationLab}]' --query 'Instances[0].InstanceId'  --output text --region $REGION)

echo "Instance created: $INSTANCE_ID"

echo "Waiting for instance to enter running state..."

aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $REGION

PUBLIC_IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text --region $REGION)

echo "====================================="
echo "EC2 INSTANCE CREATED SUCCESSFULLY"
echo "====================================="
echo "Instance ID : $INSTANCE_ID"
echo "Public IP   : $PUBLIC_IP"
echo "Key Pair    : ${KEY_NAME}.pem"
