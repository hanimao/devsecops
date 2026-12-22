variable "project" {
  type = string
  default = "devsecops"
}
  variable "task_cpu" {
    type = number
    default = "256"
    
  }
  variable "task_memory" {
    type = number
    default = "512"
    
  }
  variable "image_tag" {
    type = string
    default = "634188077338.dkr.ecr.eu-west-2.amazonaws.com/devsecops-app:latest"
    
  }

  variable "container_port" {
    type = number
    default = "3000"
    
  }

  variable "ecs_sg_id" {
    type = string
}
variable "target_group_arn" {
  type = string
  
}

variable "private_subnet_ids" {
  type = list(string)
  
}