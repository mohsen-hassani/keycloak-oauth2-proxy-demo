module "server" {
  source = "./modules/server"

  project_name  = var.project_name
  environment   = var.environment
  instance_type = var.instance_type
}
