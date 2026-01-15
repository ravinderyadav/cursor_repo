terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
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

resource "random_id" "logs" {
  byte_length = 4
}

resource "random_id" "operations" {
  byte_length = 4
}

resource "random_id" "config" {
  byte_length = 4
}

resource "aws_s3_bucket" "logs" {
  bucket        = "logs-${random_id.logs.hex}"
  force_destroy = false

  tags = {
    Name        = "logs"
    Environment = "dev"
  }
}

resource "aws_s3_bucket" "operations" {
  provider      = aws.west
  bucket        = "operations-${random_id.operations.hex}"
  force_destroy = false

  tags = {
    Name        = "operations"
    Environment = "dev"
  }
}

resource "aws_s3_bucket" "config" {
  provider      = aws.eu
  bucket        = "config-${random_id.config.hex}"
  force_destroy = false

  tags = {
    Name        = "config"
    Environment = "dev"
  }
}

output "bucket_names" {
  value = {
    logs       = aws_s3_bucket.logs.bucket
    operations = aws_s3_bucket.operations.bucket
    config     = aws_s3_bucket.config.bucket
  }
}
