output "vpc_id" {
    value = aws_vpc.this_vpc.id
}

output "vpc_cidr" {
  value = aws_vpc.this_vpc.cidr_block
}

output "public_subnet_ids" {
  value = {
    for key, subnet in aws_subnet.public : key => subnet.id
  }
}

output "private_subnet_ids" {
  value = {
    for key, subnet in aws_subnet.private : key => subnet.id
  }
}

output "database_subnet_ids" {
  value = {
    for key, subnet in aws_subnet.database : key => subnet.id
  }
}

output "public_route_table_id" {
  value = aws_route_table.public.id
}

output "private_route_table_ids" {
  value = {
    for key, route_table in aws_route_table.private : key => route_table.id
  }
} 

output "database_route_table_ids" {
  value = {
    for key, route_table in aws_route_table.database_rt : key => route_table.id
  }
}