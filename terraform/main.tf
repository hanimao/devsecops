module "vpc" {
  source = "./modules/vpc"
}

module "ecs" {
  source    = "./modules/ecs"
  ecs_sg_id = module.securitygroup.ecs_sg_id
  target_group_arn   = module.alb.target_group_arn
  private_subnet_ids = module.vpc.private_subnet_ids
  execution_role_arn = module.iam.ecs_execution_role_arn
  task_role_arn      = module.iam.ecs_task_role_arn
  secret_arn         = module.iam.secret_arn
  image_tag          = var.image_tag
  
depends_on = [module.alb]
}


 
module "alb" {
    source            = "./modules/alb"
    vpc_id            = module.vpc.vpc_id
    public_subnet_ids = module.vpc.public_subnet_ids
    alb_sg_id         = module.securitygroup.alb_sg_id
    certificate_arn = module.iam.certificate_arn

}

module "iam" {
  source = "./modules/iam"
  aws_dns_name = module.alb.aws_dns_name
  alb_zone_id = module.alb.alb_zone_id
  }

module "oidc" {
  source = "./modules/oidc" 
}

module "securitygroup" {
  source = "./modules/securitygroup"  
  vpc_id = module.vpc.vpc_id
  private_route_table_id = module.vpc.private_route_table_id
  private_subnet_ids = module.vpc.private_subnet_ids
}


module "waf" {
  source = "./modules/waf"
  alb_arn = module.alb.alb_arn
}