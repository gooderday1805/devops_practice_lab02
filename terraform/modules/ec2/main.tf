# Tim AMI Amazon Linux 2023 moi nhat (chi DOC)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

# (1) EC2 public - bastion
resource "aws_instance" "public" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.public_sg_id]
  key_name               = var.key_name

  ebs_optimized               = true
  
  #checkov:skip=CKV_AWS_130:Public subnet can IP public cho bastion, dung thiet ke
  associate_public_ip_address = true

  #  Default log 5 phút 1 lần -> Tốn phí nhưng ít -> 1 phút Log 1 lần
  monitoring = true
  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = { Name = "${var.name}-public-ec2" }
}

# (2) EC2 private - khong co IP public
resource "aws_instance" "private" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [var.private_sg_id]
  key_name               = var.key_name

  associate_public_ip_address = false
  ebs_optimized               = true

  #  Default log 5 phút 1 lần -> Tốn phí nhưng ít -> 1 phút Log 1 lần
  monitoring = true
  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = { Name = "${var.name}-private-ec2" }
}