
variable "public_subnets" {
  default = {
    "eu-west-2a" = "10.0.1.0/24"
    "eu-west-2b" = "10.0.2.0/24"
  }
  type = map(string)
}

variable "private_subnets" {
  default = {
    "eu-west-2a" = "10.0.3.0/24"
    "eu-west-2b" = "10.0.4.0/24"
  }
  type = map(string)
}


