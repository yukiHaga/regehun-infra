locals {
  name_prefix = "${var.project}-${var.env}"
}

# ==========================================
# 1. DBパスワードの自動生成 & SSM Parameter Store への暗号化保存
# ==========================================
resource "random_password" "db_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?" # RDSでエラーになりやすい記号（@, /, ", \）を除外
}

resource "aws_ssm_parameter" "db_password" {
  name        = "/${var.project}/${var.env}/DB_PASSWORD"
  description = "RDS MySQL master password for ${local.name_prefix}"
  type        = "SecureString"
  value       = random_password.db_password.result

  tags = {
    Name = "${local.name_prefix}-db-password"
  }
}

# ==========================================
# 2. DB用セキュリティグループ（VPC内からの3306番ポートのみ許可）
# ==========================================
resource "aws_security_group" "db" {
  name        = "${local.name_prefix}-db-sg"
  description = "Security group for RDS MySQL"
  vpc_id      = var.vpc_id

  # ※ 後でフェーズ5でECSのセキュリティグループができたら、さらに厳密に「ECS SGからのみ」に絞ることも可能
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-db-sg"
  }
}

# ==========================================
# 3. DBサブネットグループ & パラメータグループ（utf8mb4対応）
# ==========================================
resource "aws_db_subnet_group" "this" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = var.private_db_subnet_ids

  tags = {
    Name = "${local.name_prefix}-db-subnet-group"
  }
}

resource "aws_db_parameter_group" "this" {
  name   = "${local.name_prefix}-mysql80-pg"
  family = "mysql8.0"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "character_set_client"
    value = "utf8mb4"
  }

  tags = {
    Name = "${local.name_prefix}-mysql80-pg"
  }
}

# ==========================================
# 4. RDS for MySQL インスタンス本体（シングルAZ・コスト最適化）
# ==========================================
resource "aws_db_instance" "this" {
  identifier        = "${local.name_prefix}-mysql"
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = var.instance_class
  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  parameter_group_name   = aws_db_parameter_group.this.name

  multi_az            = false # dev環境はコスト優先でシングルAZ（prodではtrueにする）
  publicly_accessible = false # インターネットからの直接アクセスを完全遮断
  skip_final_snapshot = true  # dev環境で destroy しやすいようにスナップショット省略
  backup_retention_period = 1 # 自動バックアップ保持日数（1日）

  tags = {
    Name = "${local.name_prefix}-mysql"
  }
}
