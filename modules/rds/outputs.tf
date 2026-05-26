output "endpoint" {
  value = aws_db_instance.this.endpoint
}

output "master_password" {
  value     = random_password.master.result
  sensitive = true
}

output "security_group_id" {
  value = aws_security_group.rds.id
}
