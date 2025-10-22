resource "aws_vpc" "main" {
  cidr_block = local.vpc_cidr
  instance_tenancy = "default"

  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.vpc_name}"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.vpc_name} IGW"
  }
}

resource "aws_eip" "nat" {
  for_each = local.availability_zones
  domain   = "vpc"

  tags = {
    Name = "${local.vpc_name} ${each.key}"
  }
}

resource "aws_nat_gateway" "gw" {
  for_each = local.availability_zones
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = {
    Name = "gw NAT ${each.key}"
  }

  depends_on = [aws_internet_gateway.gw]
}

# Public
resource "aws_subnet" "public" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id
  cidr_block = local.public_subnet_cidrs[each.key]

  availability_zone = each.key

  tags = {
    Name = "${local.vpc_name} PUBLIC ${each.key}"
  }
}

resource "aws_route_table" "public" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "${local.vpc_name} PUBLIC ${each.key}"
  }
}

resource "aws_route_table_association" "public" {
  for_each = local.availability_zones
  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public[each.key].id
}

# Private
resource "aws_subnet" "private" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id
  cidr_block = local.private_subnet_cidrs[each.key]

  availability_zone = each.key

  tags = {
    Name = "${local.vpc_name} Private ${each.key}"
  }
}

resource "aws_route_table" "private" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.gw[each.key].id
  }

  tags = {
    Name = "${local.vpc_name} Private ${each.key}"
  }
}

resource "aws_route_table_association" "private" {
  for_each = local.availability_zones
  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}
