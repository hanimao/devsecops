variable "project" {
  type = string
  default = "devsecops"
}

variable "alb_sg_id" {
    type = string
  
}

variable "vpc_id" {
  type = string
}

variable "certificate_arn" {
  type = string
}

variable "public_subnet_ids" {
 type = list(string)
  
}