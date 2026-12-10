variable "name" { type = string }

resource "aws_dynamodb_table" "this" {
  name         = var.name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"
  attribute {
    name = "pk"
    type = "S"
  }
}

resource "aws_dynamodb_table_item" "seed" {
  table_name = aws_dynamodb_table.this.name
  hash_key   = aws_dynamodb_table.this.hash_key
  item       = jsonencode({ pk = { S = "seed" }, msg = { S = "hello from terraform" } })
}

output "name" { value = aws_dynamodb_table.this.name }
output "arn"  { value = aws_dynamodb_table.this.arn }
