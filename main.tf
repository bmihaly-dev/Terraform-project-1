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
  source        = "./modules/bastion"
  project_name  = var.project_name
  count         = var.do_i_want_bastion ? 1 : 0
  vpc_id        = module.vpc.bmisi_demo_id
  subnet_id     = module.vpc.public_subnet_id
  key_pair_name = aws_key_pair.main.key_name
  ami_id        = data.aws_ami.ubuntu.id


  ssh_ingress_cidr = "0.0.0.0/0"
}

module "webapp_1" {
  source         = "./modules/webapp_1"
  vpc_id         = module.vpc.bmisi_demo_id
  subnet_id      = module.vpc.public_subnet_id
  instance_count = var.instance_count
  key_pair_name  = aws_key_pair.main.key_name
  ami_id         = data.aws_ami.ubuntu.id
}

module "s3_with_policies" {
  source = "./modules/s3_with_policies"

  bucket_name = var.bucket_name_policies
  folder_prefixes = var.folder_prefixes

  # Optional: attach demo policies for quick testing
  example_user_name = var.example_user_name
  example_role_name = var.example_role_name
}

module "static_site" {
  source = "./modules/s3_cf_static_site"

  bucket_name = var.bucket_name_static
  index_document      = var.index_document
  error_document      = var.error_document
  enable_spa_fallback = var.enable_spa_fallback

  price_class     = var.price_class
  aliases         = var.aliases
  certificate_arn = var.certificate_arn

  # Pass-through demo content if you want to override defaults:
  index_html_content = coalesce(var.index_html_content, "<!doctype html><html><head><meta charset='utf-8'><title>Home</title></head><body><h1>Hello from root!</h1></body></html>")
  error_html_content = coalesce(var.error_html_content, "<!doctype html><html><head><meta charset='utf-8'><title>Not found</title></head><body><h1>404</h1></body></html>")
}