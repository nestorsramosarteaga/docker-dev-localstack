#!/bin/bash
# Usage: create_public_bucket <bucket> [policy-file]
# Idempotent: creates the bucket and, if a policy is given, makes its paths publicly readable.
create_public_bucket() {
  local bucket="$1"
  local policy="$2"

  echo "Ensuring bucket ${bucket} exists..."
  awslocal s3 mb "s3://${bucket}" --region=us-east-1 2>/dev/null || true

  if [ -n "$policy" ]; then
    echo "Applying bucket policy to ${bucket}..."
    awslocal s3api put-bucket-policy \
      --bucket "$bucket" \
      --policy "file://${policy}" \
      --region=us-east-1

    echo "Deleting public access block..."
    awslocal s3api delete-public-access-block \
      --bucket "$bucket" 2>/dev/null || true

    echo "Setting public read ACL..."
    awslocal s3api put-bucket-acl \
      --bucket "$bucket" \
      --acl public-read \
      --region=us-east-1 2>/dev/null || true
  fi

  echo "LocalStack S3 init for ${bucket} complete."
}
