variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "project" {
  type    = string
  default = "devsecops"
}

variable "domain_name" {
  type = string
}

variable "subdomain" {
  type    = string
  default = "sentinal.hanimao.com"
}

variable "github_repo" {
  type = string
}

variable "image_tag" {
  type = string
}