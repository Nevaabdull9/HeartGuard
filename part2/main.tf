provider "aws" {
  region = var.region
}

locals {
  # Two subnets in different AZs for RDS subnet group
  db_subnet_ids = [
    var.subnet_id,   # us-west-1a
    var.subnet_id_2  # us-west-1b
  ]
}

/* ---------------------- *
 * Security Configuration *
 * ---------------------- */

resource "aws_security_group" "prj_03_sg" {
  name        = "prj_03_sg"
  description = "Allow HTTP (5000) from anywhere"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "postgres_sg" {
  name        = "postgres_sg"
  description = "Allow Postgres access only from the app SG"
  vpc_id      = var.vpc_id

  ingress = []

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group_rule" "postgres_ingress" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = aws_security_group.postgres_sg.id
  source_security_group_id = aws_security_group.prj_03_sg.id
}

/* --------------------- *
 * Database Configuration *
 * --------------------- */

resource "aws_db_subnet_group" "default" {
  name        = "heartdb-subnet-group"
  description = "Subnet group for Postgres RDS (must cover at least 2 AZs)"
  subnet_ids  = local.db_subnet_ids
}

resource "aws_db_instance" "postgres" {
  identifier             = "heartdb"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "heartdb"
  username               = var.db_username
  password               = var.db_password
  port                   = 5432
  publicly_accessible    = true
  skip_final_snapshot    = true

  vpc_security_group_ids = [
    aws_security_group.postgres_sg.id
  ]

  db_subnet_group_name   = aws_db_subnet_group.default.name
}
