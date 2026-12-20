output "ecr_repository_url" {
  value = aws_ecr_repository.api.repository_url
}

output "front_bucket_id" {
  value = aws_s3_bucket.front.id
}

output "front_bucket_arn" {
  value = aws_s3_bucket.front.arn
}

output "front_bucket_regional_domain_name" {
  value = aws_s3_bucket.front.bucket_regional_domain_name
}

output "uploads_bucket_id" {
  value = aws_s3_bucket.uploads.id
}

output "uploads_bucket_arn" {
  value = aws_s3_bucket.uploads.arn
}
