#!/bin/bash

set -e


# VARIABLES

REGION="us-east-1"
TAG="AutomationLab"
GROUP_NAME="automation-sg"
KEY_NAME="automation-key"


# FIND EC2 INSTANCE


echo "Finding EC2 instance..."

INSTANCE_ID=$(aws ec2 describe-instances  --filters "Name=tag:Project,Values=$TAG" "Name=instance-state-name,Values=running" --query "Reservations[0].Instances[0].InstanceId" --output text --region $REGION)

if [ "$INSTANCE_ID" != "None" ]; then

  echo "Terminating EC2 instance: $INSTANCE_ID"

  aws ec2 terminate-instances --instance-ids $INSTANCE_ID --region $REGION > /dev/null

  echo "Waiting for EC2 termination..."

  aws ec2 wait instance-terminated --instance-ids $INSTANCE_ID --region $REGION

else
  echo "No running EC2 instance found."
fi

# ==============================
# DELETE SECURITY GROUP
# ==============================

echo "Finding security group..."

SG_ID=$(aws ec2 describe-security-groups --filters "Name=group-name,Values=$GROUP_NAME" --query "SecurityGroups[0].GroupId" --output text  --region $REGION)

if [ "$SG_ID" != "None" ]; then

  echo "Deleting security group: $SG_ID"

  aws ec2 delete-security-group --group-id $SG_ID --region $REGION

else
  echo "No security group found."
fi

# ==============================
# FIND S3 BUCKET
# ==============================

echo "Finding S3 bucket..."

BUCKET_NAME=$(aws s3api list-buckets --query "Buckets[?starts_with(Name, 'automation-lab-')].Name | [0]" --output text)

if [ "$BUCKET_NAME" != "None" ]; then

  echo "Deleting all object versions from bucket: $BUCKET_NAME"

  OBJECT_VERSIONS=$(aws s3api list-object-versions --bucket $BUCKET_NAME --output json)

  # Delete object versions
  aws s3api delete-objects --bucket $BUCKET_NAME --delete "$(echo $OBJECT_VERSIONS | jq '{Objects: [.Versions[] | {Key:.Key,VersionId:.VersionId}], Quiet: false}')" 2>/dev/null || true

  # Delete delete markers
  aws s3api delete-objects --bucket $BUCKET_NAME --delete "$(echo $OBJECT_VERSIONS | jq '{Objects: [.DeleteMarkers[] | {Key:.Key,VersionId:.VersionId}], Quiet: false}')" 2>/dev/null || true

  echo "Deleting bucket..."

  aws s3api delete-bucket --bucket $BUCKET_NAME --region $REGION

else
  echo "No S3 bucket found."
fi

# ==============================
# DELETE KEY PAIR
# ==============================

echo "Deleting AWS key pair..."

aws ec2 delete-key-pair --key-name $KEY_NAME --region $REGION || true

# ==============================
# DELETE LOCAL PEM FILE
# ==============================

if [ -f "${KEY_NAME}.pem" ]; then
  echo "Removing local PEM file..."
  rm -f "${KEY_NAME}.pem"
fi

# ==============================
# DONE
# ==============================

echo "====================================="
echo "CLEANUP COMPLETED SUCCESSFULLY"
echo "====================================="
