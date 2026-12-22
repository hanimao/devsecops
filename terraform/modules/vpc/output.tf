output "vpc_id" {
description = "id of vpc"
value = aws_vpc.main.id 
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  value = [for s in aws_subnet.private : s.id]
}

output "private_route_table_id" {
  value = aws_route_table.rt_private.id
}

output "public_route_table_id" {
  value = aws_route_table.rt_public.id
}