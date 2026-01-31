data "aws_ami" "nat_2" {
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


resource "aws_instance" "nat_2" {
  depends_on = [aws_internet_gateway.snowblink]

  ami                         = data.aws_ami.nat_2.id
  instance_type               = var.fcknat
  availability_zone           = var.availability_zone_2
  subnet_id                   = aws_subnet.public_2.id
  vpc_security_group_ids      = [aws_security_group.nat_2.id]
  associate_public_ip_address = true
  source_dest_check           = false
  key_name                    = aws_key_pair.snowblink.key_name

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
    encrypted   = true
  }
}


resource "aws_security_group" "nat_2" {
  name        = "nat-2"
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
    cidr_blocks = [cidrsubnet(var.cidr_block, 8, 4)]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "nat-2"
  }
}


resource "aws_route" "nat_2" {
  route_table_id         = aws_route_table.private_2.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.nat_2.primary_network_interface_id
}