resource "aws_db_subnet_group" "this" {
  name       = "acme-${var.env}-db"
  subnet_ids = var.subnet_ids
}

resource "aws_security_group" "rds" {
  name   = "acme-${var.env}-rds"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.allowed_security_groups
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "random_password" "master" {
  length  = 32
  special = false
}

resource "aws_db_instance" "this" {
  identifier              = "acme-${var.env}"
  engine                  = "postgres"
  engine_version          = "16.4"
  instance_class          = var.instance_class
  allocated_storage       = var.allocated_storage
  max_allocated_storage   = var.max_allocated_storage
  db_name                 = "acme"
  username                = "acmeadmin"
  password                = random_password.master.result
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  backup_retention_period = var.env == "prod" ? 30 : 7
  multi_az                = var.env == "prod"
  storage_encrypted       = true
  deletion_protection     = var.env == "prod"
  skip_final_snapshot     = var.env != "prod"
  performance_insights_enabled = var.env == "prod"

  tags = { Name = "acme-${var.env}-postgres" }
}
