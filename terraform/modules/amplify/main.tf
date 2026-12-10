variable "name" { type = string }

# No git repo: the site is pushed by scripts/amplify-deploy.sh (manual deployment).
resource "aws_amplify_app" "this" {
  name     = var.name
  platform = "WEB"
}

resource "aws_amplify_branch" "main" {
  app_id      = aws_amplify_app.this.id
  branch_name = "main"
  stage       = "DEVELOPMENT"
}

output "app_id"         { value = aws_amplify_app.this.id }
output "app_arn"        { value = aws_amplify_app.this.arn }
output "branch_name"    { value = aws_amplify_branch.main.branch_name }
output "default_domain" { value = aws_amplify_app.this.default_domain }
