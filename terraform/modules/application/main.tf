terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

#####################################################
#####################################################
#####################################################



resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "vpc-${var.app}"
  }
}


#####################################################
#####################################################
#####################################################


resource "aws_subnet" "public_subnet" {
  vpc_id = aws_vpc.vpc.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "subnet-public-${var.app}"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id = aws_vpc.vpc.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "subnet-private-${var.app}"
  }
}

#####################################################
#####################################################
#####################################################


resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    "Name" = "igw-${var.app}"
  }
}


#####################################################
#####################################################
#####################################################




resource "aws_route_table" "public_subnet_rt" {
  vpc_id = aws_vpc.vpc.id

  route {
      cidr_block = "0.0.0.0/0"
      gateway_id = aws_internet_gateway.igw.id
  }

  route {
    cidr_block = aws_vpc.vpc.cidr_block
    gateway_id = "local"
  }


  tags = {
    "Name" = "RT-public-${var.app}"
  }
}


resource "aws_route_table" "private_subnet_rt" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = aws_vpc.vpc.cidr_block
    gateway_id = "local"
  }

  tags = {
    "Name" = "RT-private-${var.app}"
  }
}


#####################################################
#####################################################
#####################################################


resource "aws_route_table_association" "Association_public" {
  subnet_id = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_subnet_rt.id
}


resource "aws_route_table_association" "Association_private" {
  subnet_id = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_subnet_rt.id
}



#####################################################
#####################################################
#####################################################


resource "aws_security_group" "public_sg" {
  name   = "SG-public-${var.app}"
  vpc_id = aws_vpc.vpc.id
}

resource "aws_security_group" "private_sg" {
  name   = "SG-private-${var.app}"
  vpc_id = aws_vpc.vpc.id
}


### Public Security Group Rules

resource "aws_vpc_security_group_ingress_rule" "public_sg_ssh" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "public_sg_http" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "public_sg_https" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "public_sg_app" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 5000
  to_port           = 5000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "public_sg_squid" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 3128
  to_port           = 3128
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "public_sg_icmp" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  ip_protocol       = "icmp"
  from_port         = 8
  to_port           = 0
}

resource "aws_vpc_security_group_egress_rule" "public_sg_ssh" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "public_sg_http" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "public_sg_https" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "public_sg_app" {
  security_group_id = aws_security_group.public_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 5000
  to_port           = 5000
  ip_protocol       = "tcp"
}


### Private Security Group Rules (VPC only)

resource "aws_vpc_security_group_ingress_rule" "private_sg_ssh" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "private_sg_http" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "private_sg_https" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "private_sg_app" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 5000
  to_port           = 5000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "private_sg_icmp" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  ip_protocol       = "icmp"
  from_port         = 8
  to_port           = 0
}

resource "aws_vpc_security_group_egress_rule" "private_sg_ssh" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "private_sg_http" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "private_sg_https" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "private_sg_app" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 5000
  to_port           = 5000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "private_sg_squid" {
  security_group_id = aws_security_group.private_sg.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 3128
  to_port           = 3128
  ip_protocol       = "tcp"
}





#####################################################
#####################################################
#####################################################


resource "aws_instance" "backend" {
  instance_type = var.backend_instance_type
  ami = var.backend_ami

  key_name = var.keypair

  associate_public_ip_address = true


  subnet_id = aws_subnet.public_subnet.id

  private_ip = "10.0.1.5"

  vpc_security_group_ids = [
    aws_security_group.public_sg.id
  ]


  tags = {
    Name = "Backend-${var.app}"
  }
}

resource "aws_instance" "database" {
  instance_type = var.database_instance_type
  ami = var.database_ami

  key_name = var.keypair


  subnet_id = aws_subnet.private_subnet.id

  private_ip = "10.0.2.5"

  vpc_security_group_ids = [
    aws_security_group.private_sg.id
  ]


  tags = {
    Name = "Database-${var.app}"
  }
}

