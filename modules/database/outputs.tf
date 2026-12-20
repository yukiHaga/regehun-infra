output "db_endpoint" {
  value       = aws_db_instance.this.address
  description = "RDSの接続先ホスト名（DB_HOST）"
}

output "db_name" {
  value       = aws_db_instance.this.db_name
  description = "データベース名"
}

output "db_username" {
  value       = aws_db_instance.this.username
  description = "DBユーザー名"
}

output "db_password_ssm_arn" {
  value       = aws_ssm_parameter.db_password.arn
  description = "SSM Parameter Store に保存されたDBパスワードのARN"
}

output "db_security_group_id" {
  value       = aws_security_group.db.id
  description = "DB用セキュリティグループID"
}
