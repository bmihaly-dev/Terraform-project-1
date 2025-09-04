module "vpc" {
  source       = "./modules/vpc"
  aws_region   = var.aws_region
  project_name = var.project_name

}
resource "aws_key_pair" "main" {
  key_name   = "my-keypair"
  public_key = file("~/.ssh/misi.pub")
}

module "bastion" {
  source           = "./modules/bastion"
  project_name = var.project_name
  count = var.do_i_want_bastion ? 1 : 0
  vpc_id           = module.vpc.bmisi_demo_id
  subnet_id = module.vpc.public_subnet_ids
  key_pair_name    = aws_key_pair.main.key_name

  
  ssh_ingress_cidr = "0.0.0.0/0"
}

module "webapp_1" {
  source         = "./modules/webapp_1"
  vpc_id         = module.vpc.bmisi_demo_id
  subnet_id      = module.vpc.public_subnet_ids  
  instance_count = 2                                 
  key_pair_name  = aws_key_pair.main.key_name       
}