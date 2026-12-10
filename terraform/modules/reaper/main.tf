variable "name"            { type = string }
variable "ttl_hours"       { type = number }
variable "rds_id"          { type = string }
variable "rds_arn"         { type = string }
variable "table_name"      { type = string }
variable "table_arn"       { type = string }
variable "amplify_app_id"  { type = string }
variable "amplify_app_arn" { type = string }

data "archive_file" "zip" {
  type        = "zip"
  source_file = "${path.module}/src/reaper.py"
  output_path = "${path.module}/reaper.zip"
}

resource "aws_iam_role" "fn" {
  name = "${var.name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.fn.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
# Scoped to exactly this project's three resources - nothing else can be deleted.
resource "aws_iam_role_policy" "delete" {
  name = "delete-project-resources"
  role = aws_iam_role.fn.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "rds:DeleteDBInstance", Resource = var.rds_arn },
      { Effect = "Allow", Action = "dynamodb:DeleteTable", Resource = var.table_arn },
      { Effect = "Allow", Action = "amplify:DeleteApp", Resource = var.amplify_app_arn },
    ]
  })
}

resource "aws_lambda_function" "this" {
  function_name    = var.name
  role             = aws_iam_role.fn.arn
  runtime          = "python3.12"
  handler          = "reaper.handler"
  filename         = data.archive_file.zip.output_path
  source_code_hash = data.archive_file.zip.output_base64sha256
  timeout          = 60
  environment {
    variables = {
      RDS_ID         = var.rds_id
      TABLE_NAME     = var.table_name
      AMPLIFY_APP_ID = var.amplify_app_id
    }
  }
  depends_on = [aws_iam_role_policy_attachment.logs]
}

resource "time_offset" "expiry" { offset_hours = var.ttl_hours }

resource "aws_iam_role" "scheduler" {
  name = "${var.name}-scheduler"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "scheduler.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy" "scheduler" {
  name = "invoke-reaper"
  role = aws_iam_role.scheduler.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "lambda:InvokeFunction", Resource = aws_lambda_function.this.arn }]
  })
}

resource "aws_scheduler_schedule" "ttl" {
  name                         = "${var.name}-ttl"
  schedule_expression          = "at(${formatdate("YYYY-MM-DD'T'hh:mm:ss", time_offset.expiry.rfc3339)})"
  schedule_expression_timezone = "UTC"
  flexible_time_window { mode = "OFF" }
  target {
    arn      = aws_lambda_function.this.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = "{}"
  }
}

output "schedule_name" { value = aws_scheduler_schedule.ttl.name }
output "fires_at"      { value = time_offset.expiry.rfc3339 }
