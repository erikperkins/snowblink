resource "aws_subnet" "public_2" {
  vpc_id            = aws_vpc.snowblink.id
  cidr_block        = cidrsubnet(var.cidr_block, 8, 2)
  availability_zone = var.availability_zone_2

  tags = {
    Name                        = "Public subnet 2"
    "kubernetes.io/role/elb"    = "1"
    "kubernetes.io/cluster/snowblink" = "owned"
  }
}


resource "aws_route_table" "public_2" {
  vpc_id = aws_vpc.snowblink.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.snowblink.id
  }

  tags = {
    Name = "Public route table 2"
  }
}


resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_2.id
}