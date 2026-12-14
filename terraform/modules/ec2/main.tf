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
# Khong can associate_public_ip_address: public subnet da tu cap IP public
resource "aws_instance" "public" {
  #checkov:skip=CKV2_AWS_41:May khong goi dich vu AWS nao nen khong can IAM role
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.public_sg_id]
  key_name               = var.key_name
  ebs_optimized          = true

  # Mac dinh 5 phut ghi so lieu 1 lan; bat detailed monitoring = 1 phut (phi rat nho)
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
  #checkov:skip=CKV2_AWS_41:May khong goi dich vu AWS nao nen khong can IAM role
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [var.private_sg_id]
  key_name                    = var.key_name
  associate_public_ip_address = false
  ebs_optimized               = true

  # Mac dinh 5 phut ghi so lieu 1 lan; bat detailed monitoring = 1 phut (phi rat nho)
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