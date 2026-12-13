output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = [aws_subnet.public_1a.id, aws_subnet.public_1c.id]
}

output "private_app_subnet_ids" {
  value = [aws_subnet.private_app_1a.id, aws_subnet.private_app_1c.id]
}

output "private_db_subnet_ids" {
  value = [aws_subnet.private_db_1a.id, aws_subnet.private_db_1c.id]
}
