variable "region" {
  type    = string
  default = "us-east-1"
  validation {
    condition     = var.region == "us-east-1"
    error_message = "This project is locked to us-east-1."
  }
}

variable "project_name" {
  type    = string
  default = "explore-credits"
}

variable "budget_email" { type = string }

variable "monthly_budget_usd" {
  type    = number
  default = 10
}

variable "ttl_hours" {
  type    = number
  default = 24
  validation {
    condition     = var.ttl_hours >= 1 && var.ttl_hours <= 168
    error_message = "ttl_hours must be 1-168."
  }
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
  validation {
    condition     = contains(["db.t3.micro", "db.t4g.micro"], var.db_instance_class)
    error_message = "Cost guard: only db.t3.micro / db.t4g.micro allowed."
  }
}

variable "lambda_url_auth" {
  type    = string
  default = "AWS_IAM"
  validation {
    condition     = contains(["AWS_IAM", "NONE"], var.lambda_url_auth)
    error_message = "AWS_IAM or NONE."
  }
}

# EC2 reward already earned -> never create another one for credits.
variable "enable_ec2" {
  type    = bool
  default = false
}
