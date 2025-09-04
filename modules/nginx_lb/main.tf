locals {
  upstream_servers = join("\n", [for ip in var.backend_ips : "        server ${ip}:80 max_fails=3 fail_timeout=10s;"])
}

data "aws_ami" "ubuntu_2404" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-*24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "nginx_lb" {
  name   = "${var.project_name}-nginx-lb-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-nginx-lb-sg"
  }
}

resource "aws_instance" "nginx_lb" {
  ami                         = data.aws_ami.ubuntu_2404.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.nginx_lb.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  tags = { Name = "${var.project_name}-nginx-lb" }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y nginx
    rm -f /etc/nginx/sites-enabled/default || true

    cat > /etc/nginx/conf.d/lb.conf <<CONF
    upstream web_backend {
        least_conn;
${local.upstream_servers}
    }
    server {
        listen 80 default_server;
        server_name _;
        location /health { return 200 'ok'; add_header Content-Type text/plain; }
        location / {
            proxy_pass http://web_backend;
            proxy_http_version 1.1;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
            proxy_connect_timeout 5s;
            proxy_read_timeout 60s;
            proxy_send_timeout 60s;
        }
    }
CONF
    nginx -t
    systemctl enable nginx
    systemctl restart nginx
  EOF
}