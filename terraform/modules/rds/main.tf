variable "identifier"     { type = string }
variable "instance_class" { type = string }

data "aws_vpc" "default" { default = true }
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnets"
  subnet_ids = data.aws_subnets.default.ids
}

# No ingress rules at all: nothing can reach the DB. It only needs to exist.
resource "aws_security_group" "db" {
  name        = "${var.identifier}-sg"
  description = "No inbound access"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_db_instance" "this" {
  identifier                  = var.identifier
  engine                      = "mysql"
  instance_class              = var.instance_class
  allocated_storage           = 20
  storage_type                = "gp2"
  storage_encrypted           = true
  db_name                     = "appdb"
  username                    = "admin"
  manage_master_user_password = true
  publicly_accessible         = false
  multi_az                    = false
  backup_retention_period     = 1
  skip_final_snapshot         = true
  delete_automated_backups    = true
  deletion_protection         = false
  apply_immediately           = true
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = [aws_security_group.db.id]
}

output "identifier" { value = aws_db_instance.this.identifier }
output "arn"        { value = aws_db_instance.this.arn }
