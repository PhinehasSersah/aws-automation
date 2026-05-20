
#!/bin/bash

set -e


# VARIABLES

REGION="us-east-1"
TAG="AutomationLab"

BUCKET_NAME="automation-lab-$(date +%s)"

SAMPLE_FILE="sample.txt"

# CREATE SAMPLE FILE

echo "Creating sample file..."

echo "Hello from AWS Automation Project" > $SAMPLE_FILE


# CREATE S3 BUCKET


echo "Creating S3 bucket..."

aws s3api create-bucket  --bucket $BUCKET_NAME --region $REGION

echo "Bucket created: $BUCKET_NAME"


# ENABLE VERSIONING

echo "Enabling bucket versioning..."

aws s3api put-bucket-versioning   --bucket $BUCKET_NAME  --versioning-configuration Status=Enabled


# TAG BUCKET

echo "Tagging bucket..."

aws s3api put-bucket-tagging  --bucket $BUCKET_NAME --tagging "TagSet=[{Key=Project,Value=$TAG}]"


# UPLOAD SAMPLE FILE

echo "Uploading sample file..."

aws s3 cp $SAMPLE_FILE s3://$BUCKET_NAME/

# ==============================
# DONE
# ==============================

echo "====================================="
echo "S3 BUCKET CREATED SUCCESSFULLY"
echo "====================================="
echo "Bucket Name : $BUCKET_NAME"
