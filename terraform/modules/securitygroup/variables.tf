variable "region" {
  default = "eu-west-2"
}



  variable "vpc_id" {
    type = string
    
  }

variable "private_route_table_id" {
  type = string
  
}
variable "private_subnet_ids" {
  type = list(string)
  
}

