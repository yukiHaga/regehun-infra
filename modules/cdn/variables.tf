variable "project" {
  type        = string
  description = "プロジェクト名（regehun）"
}

variable "env" {
  type        = string
  description = "環境名（dev, prodなど）"
}

variable "front_domain_name" {
  type        = string
  description = "フロント用ドメイン名（dev.regex-hunting.com）"
}

variable "api_domain_name" {
  type        = string
  description = "API用ドメイン名（dev-api.regex-hunting.com）"
}

variable "front_bucket_id" {
  type        = string
  description = "フロント配信用S3バケット名"
}

variable "front_bucket_arn" {
  type        = string
  description = "フロント配信用S3バケットARN"
}

variable "front_bucket_regional_domain_name" {
  type        = string
  description = "フロント配信用S3バケットのリージョナルドメイン名"
}

variable "alb_dns_name" {
  type        = string
  description = "ALBのDNS名"
}

variable "alb_zone_id" {
  type        = string
  description = "ALBのホストゾーンID"
}

variable "my_ipv4_list" {
  type    = list(string)
  default = []
}

