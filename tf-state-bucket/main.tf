module "s3_bucket" {
  source = "git::https://github.com/ashishgargaws09/aws-modules.git//s3?ref=main"

  bucket_name = var.bucket_name
  tags        = var.tags

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets

  object_ownership  = var.object_ownership
  versioning_status = var.versioning_status
  sse_algorithm     = var.sse_algorithm
}
