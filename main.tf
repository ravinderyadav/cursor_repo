terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "west"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu"
  region = "eu-west-2"
}

data "aws_caller_identity" "current" {}

variable "name_prefix" {
  description = "Prefix for bucket names (lowercase letters, numbers, hyphens)."
  type        = string
  default     = "example"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.name_prefix))
    error_message = "name_prefix must be 3-63 chars, lowercase alphanumerics and hyphens, and cannot start/end with a hyphen."
  }
}

variable "environment" {
  description = "Environment tag value (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "force_destroy" {
  description = "If true, buckets will be deleted even if they contain objects."
  type        = bool
  default     = false
}

locals {
  account_id = data.aws_caller_identity.current.account_id

  bucket_logs       = "${var.name_prefix}-${local.account_id}-logs-us-east-1"
  bucket_operations = "${var.name_prefix}-${local.account_id}-operations-us-west-2"
  bucket_config     = "${var.name_prefix}-${local.account_id}-config-eu-west-2"

  tags = {
    ManagedBy   = "Terraform"
    Environment = var.environment
    Project     = var.name_prefix
  }
}

resource "aws_s3_bucket" "logs" {
  bucket        = local.bucket_logs
  force_destroy = var.force_destroy
  tags          = merge(local.tags, { Name = local.bucket_logs })
}

resource "aws_s3_bucket" "operations" {
  provider      = aws.west
  bucket        = local.bucket_operations
  force_destroy = var.force_destroy
  tags          = merge(local.tags, { Name = local.bucket_operations })
}

resource "aws_s3_bucket" "config" {
  provider      = aws.eu
  bucket        = local.bucket_config
  force_destroy = var.force_destroy
  tags          = merge(local.tags, { Name = local.bucket_config })
}

resource "aws_s3_bucket_ownership_controls" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_ownership_controls" "operations" {
  provider = aws.west
  bucket   = aws_s3_bucket.operations.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_ownership_controls" "config" {
  provider = aws.eu
  bucket   = aws_s3_bucket.config.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "operations" {
  provider                = aws.west
  bucket                  = aws_s3_bucket.operations.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "config" {
  provider                = aws.eu
  bucket                  = aws_s3_bucket.config.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "operations" {
  provider = aws.west
  bucket   = aws_s3_bucket.operations.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "config" {
  provider = aws.eu
  bucket   = aws_s3_bucket.config.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "operations" {
  provider = aws.west
  bucket   = aws_s3_bucket.operations.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "config" {
  provider = aws.eu
  bucket   = aws_s3_bucket.config.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "bucket_names" {
  description = "Created S3 bucket names by purpose."
  value = {
    logs       = aws_s3_bucket.logs.bucket
    operations = aws_s3_bucket.operations.bucket
    config     = aws_s3_bucket.config.bucket
  }
}

output "bucket_arns" {
  description = "Created S3 bucket ARNs by purpose."
  value = {
    logs       = aws_s3_bucket.logs.arn
    operations = aws_s3_bucket.operations.arn
    config     = aws_s3_bucket.config.arn
  }
}
