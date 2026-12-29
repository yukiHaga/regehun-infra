terraform {
  required_version = "= 1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# デフォルトの接続先
provider "aws" {
  region  = "ap-northeast-1"
  profile = "regehun-dev"
}

# cloudfront用ACM証明書の参照に使用
provider "aws" {
  alias = "virginia"
  region = "us-east-1"
  profile = "regehun-dev"
}