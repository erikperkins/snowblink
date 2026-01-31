data "aws_ami" "nat_1" {
  most_recent = true

  filter {
    name   = "name"
    values = ["fck-nat-al2023-*"]
  }

  filter {
    name   = "owner-id"
    values = ["568608671756"]
  }
}


resource "aws_instance" "nat_1" {
  depends_on = [aws_internet_gateway.snowblink]

  ami                         = data.aws_ami.nat_1.id
  instance_type               = var.fcknat
  availability_zone           = var.availability_zone_1
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.nat_1.id]
  associate_public_ip_address = true
  source_dest_check           = false
  key_name                    = aws_key_pair.snowblink.key_name

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
    encrypted   = true
  }
}


resource "aws_security_group" "nat_1" {
  name        = "nat-1"
  description = "NAT instance security group"
  vpc_id      = aws_vpc.snowblink.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = [cidrsubnet(var.cidr_block, 8, 3)]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "nat-1"
  }
}


resource "aws_route" "nat_1" {
  route_table_id         = aws_route_table.private_1.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.nat_1.primary_network_interface_id
}
