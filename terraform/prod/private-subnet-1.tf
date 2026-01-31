resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.snowblink.id
  cidr_block        = cidrsubnet("10.0.0.0/16", 8, 3)
  availability_zone = var.availability_zone_1

  tags = {
    Name                              = "Private subnet 1"
    "kubernetes.io/role/internal-elb" = "1"
    "kubernetes.io/cluster/snowblink"       = "owned"
  }
}


resource "aws_route_table" "private_1" {
  vpc_id = aws_vpc.snowblink.id

  tags = {
    Name = "Private route table 1"
  }
}


resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private_1.id
}