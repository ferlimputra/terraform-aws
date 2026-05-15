module "dev" {
  source = "../../modules/app"

  region        = var.region
  instance_name = var.instance_name
  instance_type = var.instance_type
  ami_filter    = var.ami_filter
  environment   = var.environment
  min_size      = var.min_size
  max_size      = var.max_size
}
