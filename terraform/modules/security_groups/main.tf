# (1) Public SG - bao ve may bastion
resource "aws_security_group" "public" {
  #checkov:skip=CKV_AWS_24:Chi mo cho IP quan tri /32 tu bien my_ip_cidr; bien co validation chan 0.0.0.0/0
  #checkov:skip=CKV2_AWS_5:SG duoc gan vao EC2 o module ec2, Checkov khong thay qua module
  name        = "${var.name}-public-sg"
  description = "SSH chi tu IP cua nguoi dung"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from my IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.my_ip_cidr
  }

  egress {
    description = "SSH sang may private trong VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "HTTP ra Internet (cap nhat goi)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS ra Internet (cap nhat goi)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-public-sg" }
}

# (2) Private SG - chi nhan SSH tu may mang Public SG
resource "aws_security_group" "private" {
  #checkov:skip=CKV2_AWS_5:SG duoc gan vao EC2 o module ec2, Checkov khong thay qua module
  name        = "${var.name}-private-sg"
  description = "SSH chi tu public instance"
  vpc_id      = var.vpc_id

  ingress {
    description     = "SSH from public SG only"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  egress {
    description = "HTTP ra Internet qua NAT"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS ra Internet qua NAT"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-private-sg" }
}