variable "domain_name" {
  default = "Sentinel.hanimao.com"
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
