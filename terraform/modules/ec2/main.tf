# EC2 promotional reward was ALREADY earned ($20, active). This module is OFF by
# default and exists only for optional, non-credit testing (enable_ec2 = true).
variable "create" { type = bool }
variable "name"   { type = string }

data "aws_ssm_parameter" "al2023" {
  count = var.create ? 1 : 0
  name  = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "this" {
  count         = var.create ? 1 : 0
  ami           = data.aws_ssm_parameter.al2023[0].value
  instance_type = "t3.micro"
  tags          = { Name = var.name }
  root_block_device {
    volume_size = 8
    encrypted   = true
  }
}
