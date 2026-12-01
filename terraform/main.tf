terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "enable_object_lock" {
  description = "Mettre true si l'environnement autorise Object Lock"
  type        = bool
  default     = false
}

data "aws_caller_identity" "current" {}

locals {
  bucket_name = "ccdad-backup-${data.aws_caller_identity.current.account_id}"
}


resource "aws_s3_bucket_versioning" "backup" {
  bucket = local.bucket_name
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "backup" {
  bucket = local.bucket_name
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "backup" {
  bucket                  = local.bucket_name
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "backup" {
  bucket = local.bucket_name
  depends_on = [aws_s3_bucket_versioning.backup]
  rule {
    id     = "supprimer-anciennes-versions"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

resource "aws_s3_bucket_object_lock_configuration" "backup" {
  count  = var.enable_object_lock ? 1 : 0
  bucket = local.bucket_name
  rule {
    default_retention {
      mode = "GOVERNANCE"
      days = 1
    }
  }
}

output "nom_du_bucket" {
  value = local.bucket_name
}
