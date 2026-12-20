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
  description = "CORS許可するフロントエンドのドメイン（例: https://regex-hunting.com）"
}
