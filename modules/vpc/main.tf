resource "aws_vpc" "this_vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support = true
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this_vpc.id
  
  tags = {
    Name = "${var.vpc_name}_igw"
  }
}

# ------------------------------------------------------------
# Public subnets
# ------------------------------------------------------------
resource "aws_subnet" "public" {
  for_each = var.public_subnets

  vpc_id = aws_vpc.this_vpc.id
  cidr_block = each.value.cidr
  availability_zone = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name = each.value.name
    Tier = "public"
  }
}

# ------------------------------------------------------------
# Private application subnets
# ------------------------------------------------------------

resource "aws_subnet" "private" {
  for_each = var.private_subnets

  vpc_id = aws_vpc.this_vpc.id
  cidr_block = each.value.cidr
  availability_zone = each.value.az
  
  tags = {
    Name = each.value.name
    Tier = "private"
  }
}

# ------------------------------------------------------------
# Private database subnets
# ------------------------------------------------------------

resource "aws_subnet" "database" {
  for_each = var.database_prv_subnets
  vpc_id = aws_vpc.this_vpc.id
  cidr_block = each.value.cidr
  availability_zone = each.value.az 
  
  tags = {
    Name = each.value.name
    Tier = "database"
  }
  
}

# ------------------------------------------------------------
# Public route table
# ------------------------------------------------------------

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  lifecycle {
    ignore_changes = [route]
  }

  tags = {
    Name = "${var.vpc_name}_public_rt_01"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id = each.value.id
  route_table_id = aws_route_table.public.id
}

# ============================================================
# Elastic IP for NAT Gateway
# ============================================================
# Create one Elastic IP for each public subnet/AZ.
# each.key = the key from var.public_subnets
# Example:
#   web_a -> EIP for NAT Gateway in AZ-a
#   web_b -> EIP for NAT Gateway in AZ-b
#
# The EIP is NOT placed inside the subnet.
# It is attached to the NAT Gateway.
# ============================================================
resource "aws_eip" "nat" {
  for_each = var.public_subnets
  domain = "vpc"

  tags = {
    Name = "${var.vpc_name}_nat_eip_${each.key}"
  }
}

# ============================================================
# NAT Gateway
# ============================================================
# Create one NAT Gateway for each public subnet/AZ.
#
# NAT Gateway is placed INSIDE a public subnet.
# The NAT Gateway uses the EIP created above


resource "aws_nat_gateway" "this" {
  # Create one NAT Gateway for every public subnet
  for_each = var.public_subnets

  # Attach the matching EIP to this NAT Gateway
  # each.key = current key from public_subnets
  # web_a -> aws_eip.nat["web_a"]
  # web_b -> aws_eip.nat["web_b"]
  allocation_id = aws_eip.nat[each.key].id

  # Place the NAT Gateway inside the matching public subnet
  # web_a -> aws_subnet.public["web_a"]
  # web_b -> aws_subnet.public["web_b"]
  subnet_id = aws_subnet.public[each.key].id
  
   # Make sure Internet Gateway exists before NAT Gateway
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "${var.vpc_name}_nat_gw_${each.key}"
  }
}


# ------------------------------------------------------------
# Private application route tables
# ------------------------------------------------------------

resource "aws_route_table" "private" {
  for_each = var.private_subnets

  # Attach route table to this VPC
  vpc_id = aws_vpc.this_vpc.id

  route {
    # Send internet traffic to NAT
    cidr_block = "0.0.0.0/0"

    # Find the NAT Gateway for this AZ
    # each.key = current private subnet key
    # Public subnet key helps find the matching NAT
    nat_gateway_id = aws_nat_gateway.this[
      contains(keys(var.public_subnets), each.key) ? each.key : keys(var.public_subnets)[0]
      ].id
  }

   lifecycle {
    ignore_changes = [route]
  }

  tags = {
    Name = "${var.vpc_name}_private_rt_${each.key}"
  }
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}

# ------------------------------------------------------------
# Database route tables
# No default Internet route
# ------------------------------------------------------------
resource "aws_route_table" "database_rt" {
    for_each = var.database_prv_subnets

    vpc_id = aws_vpc.this_vpc.id

    tags = {
      Name = "${var.vpc_name}_database_rt_${each.key}"
    }
}

resource "aws_route_table_association" "database_rt_assoc" {
    for_each = aws_subnet.database

    subnet_id = each.value.id
    route_table_id = aws_route_table.database_rt[each.key].id
}