output "cloudfront_distribution_id" {
  description = "CloudFrontディストリビューションID（フェーズ7のキャッシュ削除用）"
  value       = aws_cloudfront_distribution.front.id
}

output "cloudfront_domain_name" {
  description = "CloudFrontのデフォルトドメイン名"
  value       = aws_cloudfront_distribution.front.domain_name
}
