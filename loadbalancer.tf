locals {
  # Terraform régebbi verziókhoz: csak replace + lower
  project_slug = replace(
    replace(
      replace(
        replace(lower(var.project_name), "_", "-"),
      " ", "-"),
    ".", "-"),
  "/", "-")

  nlb_name = substr("${local.project_slug}-nlb", 0, 32)
  tg_name  = substr("${local.project_slug}-tg-8080", 0, 32)
}
resource "aws_lb" "nlb" {
  name               = local.nlb_name
  load_balancer_type = "network"
  internal           = false
  subnets            = module.vpc.public_subnet_ids # list of subnets (1+; preferably 2+ AZs)

  tags = {
    Name = "${var.project_name}-nlb"
  }
}

# Target group on TCP:8080, targeting IPs (the instances' private IPs)
resource "aws_lb_target_group" "web_tg" {
  name        = local.tg_name
  port        = 8080
  protocol    = "TCP"
  vpc_id      = module.vpc.bmisi_demo_id # if your VPC output is different, use that (e.g., bmisi_demo_id)
  target_type = "ip"

  health_check {
    protocol            = "TCP"
    port                = "traffic-port"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-tg-8080"
  }
}

# Listener on :8080 forwards to the target group
resource "aws_lb_listener" "tcp_8080" {
  load_balancer_arn = aws_lb.nlb.arn
  port              = 8080
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

resource "aws_lb_target_group_attachment" "web_targets" {
  count            = length(module.webapp_1.private_ips)
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = module.webapp_1.private_ips[count.index]
  port             = 8080
}