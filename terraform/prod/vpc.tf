resource "aws_vpc" "snowblink" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "snowblink VPC"
  }
}


resource "aws_internet_gateway" "snowblink" {
  vpc_id = aws_vpc.snowblink.id

  tags = {
    Name = "snowblink internet gateway"
  }
}