resource "aws_instance" "web" {
  count                       = var.instance_count
  ami                         = "ami-0a116fa7c861dd5f9"
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.webapp.id]
  associate_public_ip_address = true
  key_name                    = var.key_pair_name
 
}


resource "aws_security_group" "webapp" {
  name   = "webapp1-sg"
  vpc_id = var.vpc_id
}


resource "aws_vpc_security_group_ingress_rule" "ssh_22" {
  security_group_id = aws_security_group.webapp.id
  cidr_ipv4         = "0.0.0.0/0"   # élesben szűkítsd!
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "http_8080" {
  security_group_id = aws_security_group.webapp.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}


resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.webapp.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

