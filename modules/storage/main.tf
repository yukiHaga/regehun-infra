locals {
  name_prefix = "${var.project}-${var.env}"
}

# 現在のAWSアカウントIDを自動取得（バケット名の重複防止に使う）
data "aws_caller_identity" "current" {}

# ==========================================
# 1. ECR リポジトリ（Rails API用コンテナイメージ置き場）
# ==========================================
resource "aws_ecr_repository" "api" {
  name                 = "${local.name_prefix}-api"
  image_tag_mutability = "MUTABLE"
  force_delete         = true # 削除時にイメージが残っていても消せるようにする（dev向け）

  image_scanning_configuration {
    scan_on_push = true # Push時に脆弱性スキャンを自動実行
  }

  tags = {
    Name = "${local.name_prefix}-api"
  }
}

# 古いDockerイメージを自動削除して課金を防ぐルール（最新5世代のみ保持）
resource "aws_ecr_lifecycle_policy" "api" {
  repository = aws_ecr_repository.api.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 5 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# ==========================================
# 2. フロントエンド配信用 S3 バケット（Reactビルド資材置き場）
# ==========================================
resource "aws_s3_bucket" "front" {
  bucket        = "${local.name_prefix}-front-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  tags = {
    Name = "${local.name_prefix}-front"
  }
}

resource "aws_s3_bucket_public_access_block" "front" {
  bucket = aws_s3_bucket.front.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ==========================================
# 3. 画像入稿用 S3 バケット（Presigned URLアップロード用）
# ==========================================
resource "aws_s3_bucket" "uploads" {
  bucket        = "${local.name_prefix}-uploads-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  tags = {
    Name = "${local.name_prefix}-uploads"
  }
}

resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ブラウザ（React）から直接 S3 へ画像アップロード（PUT）するための CORS 設定
resource "aws_s3_bucket_cors_configuration" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "PUT", "POST", "HEAD"]
    allowed_origins = [
      "https://${var.front_domain_name}",
      "http://localhost:3000", # ローカル開発からのテスト用（不要なら削除可）
      "http://localhost:5173", # Viteローカル開発用（不要なら削除可）
    ]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}
