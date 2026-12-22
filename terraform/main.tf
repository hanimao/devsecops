module "vpc" {
  source = "./modules/vpc"
}

module "ecs" {
  source    = "./modules/ecs"
  ecs_sg_id = module.vpc.ecs_sg_id
  target_group_arn   = module.alb.target_group_arn
  private_subnet_ids = module.vpc.private_subnet_ids


  depends_on = [module.vpc, module.alb]
}

module "alb" {
    source = "./modules/alb"
    vpc_id = module.vpc.vpc_id
    certificate_arn = module.iam.certifciate_arn
    public_subnet_ids = module.vpc.public_subnet_ids
    alb_sg_id         = module.vpc.alb_sg_id

}

module "iam" {
  source = "./modules/iam"
  aws_dns_name = module.alb.aws_dns_name
  alb_zone_id = module.alb.alb_zone_id
  secret_arn = module.ecs.secret_arn
}

module "oidc" {
  source = "./modules/oidc" 
}

module "securitygroup" {
  source = "./modules/securitygroup"  
  vpc_id = module.vpc.vpc_id
  private_route_table_id = module.vpc.private_route_table_id
}


module "waf" {
  source = "./modules/waf"
  alb_arn = module.alb.alb_arn
}