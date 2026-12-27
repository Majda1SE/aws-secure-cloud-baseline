terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# 1. KMS Encryption Key with Automatic Rotation
resource "aws_kms_key" "security_key" {
  description             = "KMS key for encrypting sensitive cloud data"
  deletion_window_in_days = 10
  enable_key_rotation     = true
}

# 2. Private, Encrypted S3 Bucket
resource "aws_s3_bucket" "secure_data_bucket" {
  bucket = "majda-enterprise-secure-data-2026"
}

resource "aws_s3_bucket_public_access_block" "block_public" {
  bucket                  = aws_s3_bucket.secure_data_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encrypt_data" {
  bucket = aws_s3_bucket.secure_data_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.security_key.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.secure_data_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}
