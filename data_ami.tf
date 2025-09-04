data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  # Match 24.04 (noble) and 22.04 (jammy), gp2 & gp3 variants
  filter {
    name = "name"
    values = [
      "ubuntu/images/hvm-ssd/ubuntu-*-24.04-amd64-server-*",
      "ubuntu/images/hvm-ssd-gp3/ubuntu-*-24.04-amd64-server-*",
      "ubuntu/images/hvm-ssd/ubuntu-*-22.04-amd64-server-*",
      "ubuntu/images/hvm-ssd-gp3/ubuntu-*-22.04-amd64-server-*",
    ]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}