resource "aws_vpc" "bmisi_demo" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = var.project_name
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.bmisi_demo.id

  tags = {
    Name = "${var.project_name}-internet-gateway"
  }
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.bmisi_demo.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}



resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.bmisi_demo.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "${var.project_name}-private-subnet"
  }
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.bmisi_demo.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = {
    Name = "${var.project_name}-public-route-table"
  }

}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.bmisi_demo.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  tags = {
    Name = "${var.project_name}-private-route-table"
  }

}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id

  tags = {
    Name = "${var.project_name}-private-nat"
  }

  depends_on = [aws_internet_gateway.gw]
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "example-eip"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id

}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id

}