# # ============================================================
# # Create ONE peering connection between two VPCs
# # ============================================================

# resource "aws_vpc_peering_connection" "peering" {
    
#     # VPC that sends the peering request
#     vpc_id = var.requester_vpc_id

#      # VPC that receives the request
#     peer_vpc_id = var.accepter_vpc_id

#      # Automatically accept the peering request
#     auto_accept = true

#     tags = {
#         Name = var.peering_name
#     }
  
# }


# # ============================================================
# # DevOps VPC → App VPC
# # ============================================================

# resource "aws_route" "requester_to_accepter" {
#      # Create one route for each DevOps route table
#     for_each = var.requester_route_table_ids

#     # Current route table
#     route_table_id = each.value

#      # App VPC CIDR = destination
#     destination_cidr_block = var.accepter_vpc_cidr

#      # Send traffic through the peering connection
#     vpc_peering_connection_id = aws_vpc_peering_connection.peering.id
# }

# # ============================================================
# # App VPC → DevOps VPC
# # ============================================================

# resource "aws_route" "accepter_to_requester" {
#      # Create one route for each App route table
#     for_each = var.accepter_route_table_ids

#   # Current route table
#     route_table_id = each.value

#      # DevOps VPC CIDR = destination
#     destination_cidr_block = var.requester_vpc_cidr 

#     vpc_peering_connection_id = aws_vpc_peering_connection.peering.id

# }

