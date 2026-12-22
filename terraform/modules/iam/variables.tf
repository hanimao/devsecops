variable "domain_name" {
  default = "sentinal.hanimao.com"
}

variable "subdomain" {
  default = "hanimao.com"
}

variable "aws_dns_name" {
  type = string
  
}
variable "alb_zone_id" {
  type = string
  
}
variable "project" {
  type = string
  default = "devsecops"
  
}

variable "secret_arn" {
  type = string
  
}