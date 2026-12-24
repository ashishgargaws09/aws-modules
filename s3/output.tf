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
