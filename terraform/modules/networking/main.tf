# ==========================================
# 1. VPC
# ==========================================

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_prefix}-vpc"
  }
}


# ==========================================
# 2. Internet Gateway
# ==========================================

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.name_prefix}-igw"
  }
}


# ==========================================
# 3. Public Subnets
# ==========================================

resource "aws_subnet" "public" {
  for_each = {
    for index, az in var.availability_zones :
    az => index
  }

  vpc_id = aws_vpc.main.id

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value + 1
  )

  availability_zone = each.key

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-public-${each.value + 1}"
    Tier = "Public"
  }
}


# ==========================================
# 4. Private Subnets
# ==========================================

resource "aws_subnet" "private" {
  for_each = {
    for index, az in var.availability_zones :
    az => index
  }

  vpc_id = aws_vpc.main.id

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value + 11
  )

  availability_zone = each.key

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-private-${each.value + 1}"
    Tier = "Private"
  }
}


# ==========================================
# 5. Public Route Table
# ==========================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.name_prefix}-public-rt"
  }
}


# ==========================================
# 6. Public Internet Route
# ==========================================

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}


# ==========================================
# 7. Public Route Table Associations
# ==========================================

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}


# ==========================================
# 8. Private Route Table
# ==========================================

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.name_prefix}-private-rt"
  }
}


# ==========================================
# 9. Private Route Table Associations
# ==========================================

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}


# ==========================================
# 10. Elastic IP for NAT Gateway
# ==========================================

resource "aws_eip" "nat" {
  count = var.enable_nat_gateway ? 1 : 0

  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-nat-eip"
  }
}


# ==========================================
# 11. NAT Gateway
# ==========================================

resource "aws_nat_gateway" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  allocation_id = aws_eip.nat[0].id

  subnet_id = aws_subnet.public[
    var.availability_zones[0]
  ].id

  depends_on = [
    aws_internet_gateway.main
  ]

  tags = {
    Name = "${var.name_prefix}-nat"
  }
}


# ==========================================
# 12. Private NAT Route
# ==========================================

resource "aws_route" "private_nat" {
  count = var.enable_nat_gateway ? 1 : 0

  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[0].id
}