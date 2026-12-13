variable "project" {
  type        = string
  description = "プロジェクト名（regehun）"
}

variable "env" {
  type        = string
  description = "環境名（dev, prodなど）"
}

variable "vpc_cidr" {
  type        = string
  description = "VPCのIPアドレス範囲"
  default     = "10.0.0.0/16"
}
