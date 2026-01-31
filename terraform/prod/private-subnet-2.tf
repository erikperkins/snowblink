resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.snowblink.id
  cidr_block        = cidrsubnet("10.0.0.0/16", 8, 4)
  availability_zone = var.availability_zone_2

  tags = {
    Name                              = "Private subnet 2"
    "kubernetes.io/role/internal-elb" = "1"
    "kubernetes.io/cluster/snowblink"       = "owned"
  }
}


resource "aws_route_table" "private_2" {
  vpc_id = aws_vpc.snowblink.id

  tags = {
    Name = "Private route table 2"
  }
}


resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private_2.id
}