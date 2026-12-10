resource "random_id" "suffix" { byte_length = 3 }

locals {
  name = "${var.project_name}-${random_id.suffix.hex}"
  tags = {
    Project   = var.project_name
    Purpose   = "aws-explore-credits"
    ManagedBy = "terraform"
    Ephemeral = "true"
  }
}

module "dynamodb" {
  source = "./modules/dynamodb"
  name   = "${local.name}-table"
}

module "lambda" {
  source         = "./modules/lambda"
  name           = "${local.name}-fn"
  table_name     = module.dynamodb.name
  table_arn      = module.dynamodb.arn
  url_auth_type  = var.lambda_url_auth
}

module "rds" {
  source         = "./modules/rds"
  identifier     = "${local.name}-db"
  instance_class = var.db_instance_class
}

module "amplify" {
  source = "./modules/amplify"
  name   = "${local.name}-app"
}

module "reaper" {
  source        = "./modules/reaper"
  name          = "${local.name}-reaper"
  ttl_hours     = var.ttl_hours
  rds_id        = module.rds.identifier
  rds_arn       = module.rds.arn
  table_name    = module.dynamodb.name
  table_arn     = module.dynamodb.arn
  amplify_app_id  = module.amplify.app_id
  amplify_app_arn = module.amplify.app_arn
}

# EC2: reward already earned. Disabled by default; only for optional non-credit testing.
module "ec2" {
  source = "./modules/ec2"
  create = var.enable_ec2
  name   = "${local.name}-ec2"
}
