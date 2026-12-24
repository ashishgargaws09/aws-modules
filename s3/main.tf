variable "bucket_name" {
  description = "A globally unique S3 bucket name. Leave null to use bucket_prefix."
  type        = string
  default     = null
}

variable "bucket_prefix" {
  description = "Prefix used to generate a unique S3 bucket name when bucket_name is null."
  type        = string
  default     = "my-s3-bucket-"
}

variable "force_destroy" {
  description = "Whether to delete all objects and object versions when the bucket is destroyed."
  type        = bool
  default     = false
}

variable "object_lock_enabled" {
  description = "Whether to enable S3 Object Lock for the bucket."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to the S3 bucket."
  type        = map(string)
  default     = {}
}

variable "object_ownership" {
  description = "The object ownership setting for the bucket."
  type        = string
  default     = "BucketOwnerEnforced"

  validation {
    condition = contains(
      ["BucketOwnerPreferred", "ObjectWriter", "BucketOwnerEnforced"],
      var.object_ownership
    )
    error_message = "object_ownership must be BucketOwnerPreferred, ObjectWriter, or BucketOwnerEnforced."
  }
}

variable "block_public_acls" {
  type    = bool
  default = true
}

variable "block_public_policy" {
  type    = bool
  default = true
}

variable "ignore_public_acls" {
  type    = bool
  default = true
}

variable "restrict_public_buckets" {
  type    = bool
  default = true
}

variable "skip_destroy_public_access_block" {
  description = "Whether to skip deleting the public access block configuration when destroying the bucket."
  type        = bool
  default     = false
}

variable "versioning_status" {
  description = "The bucket versioning state."
  type        = string
  default     = "Enabled"

  validation {
    condition     = contains(["Enabled", "Suspended"], var.versioning_status)
    error_message = "versioning_status must be Enabled or Suspended."
  }
}

variable "versioning_mfa_delete" {
  description = "Whether MFA delete is enabled for the bucket."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Enabled", "Disabled"], var.versioning_mfa_delete)
    error_message = "versioning_mfa_delete must be Enabled or Disabled."
  }
}

variable "versioning_mfa" {
  description = "MFA token and serial required when changing MFA delete."
  type        = string
  default     = null
  sensitive   = true
}

variable "expected_bucket_owner" {
  description = "The AWS account ID that owns the bucket."
  type        = string
  default     = null
}

variable "sse_algorithm" {
  description = "The bucket default encryption algorithm."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "aws:kms", "aws:kms:dsse"], var.sse_algorithm)
    error_message = "sse_algorithm must be AES256, aws:kms, or aws:kms:dsse."
  }
}

variable "kms_master_key_id" {
  description = "The AWS KMS key ARN, ID, alias, or alias ARN used for bucket encryption."
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Whether Amazon S3 Bucket Keys are enabled for the bucket."
  type        = bool
  default     = true
}

resource "aws_s3_bucket" "this" {
  bucket              = var.bucket_name
  bucket_prefix       = var.bucket_name == null ? var.bucket_prefix : null
  force_destroy       = var.force_destroy
  object_lock_enabled = var.object_lock_enabled
  tags                = var.tags
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    object_ownership = var.object_ownership
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets
  skip_destroy            = var.skip_destroy_public_access_block
}

resource "aws_s3_bucket_versioning" "this" {
  bucket                = aws_s3_bucket.this.id
  expected_bucket_owner = var.expected_bucket_owner
  mfa                   = var.versioning_mfa

  versioning_configuration {
    status     = var.versioning_status
    mfa_delete = var.versioning_mfa_delete
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket                = aws_s3_bucket.this.id
  expected_bucket_owner = var.expected_bucket_owner

  rule {
    bucket_key_enabled = var.bucket_key_enabled

    apply_server_side_encryption_by_default {
      kms_master_key_id = var.kms_master_key_id
      sse_algorithm     = var.sse_algorithm
    }
  }
}

output "s3_bucket_id" {
  description = "The name of the S3 bucket."
  value       = aws_s3_bucket.this.id
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket."
  value       = aws_s3_bucket.this.arn
}

output "s3_bucket_region" {
  description = "The AWS Region in which the bucket is created."
  value       = aws_s3_bucket.this.region
}
