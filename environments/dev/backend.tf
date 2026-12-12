terraform {
  backend "s3" {
    bucket       = "regehun-dev-311014352628-ap-northeast-1-an"
    key          = "dev/terraform.tfstate"
    region       = "ap-northeast-1"
    profile      = "regehun-dev"
    use_lockfile = true
  }
}
