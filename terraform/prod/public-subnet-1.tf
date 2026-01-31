resource "aws_subnet" "public_1" {
  vpc_id            = aws_vpc.snowblink.id
  cidr_block        = cidrsubnet(var.cidr_block, 8, 1)
  availability_zone = var.availability_zone_1

  tags = {
    Name                        = "Public subnet 1"
    "kubernetes.io/role/elb"    = "1"
    "kubernetes.io/cluster/snowblink" = "owned"
  }
}


resource "aws_route_table" "public_1" {
  vpc_id = aws_vpc.snowblink.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.snowblink.id
  }

  tags = {
    Name = "Public route table"
  }
}


resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_1.id
}