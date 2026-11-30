terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    local = {
      source = "hashicorp/local"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_key_pair" "devops" {
  key_name   = "devops-key"
  public_key = file(pathexpand(var.ssh_key_path))
}

resource "aws_instance" "vm" {
  for_each = var.instances

  ami           = var.ami_id
  instance_type = each.value.instance_type

  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.main.id
  ]

  key_name = aws_key_pair.devops.key_name

  root_block_device {
    volume_size           = each.value.disk_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  user_data = "#cloud-config\n${yamlencode({
    hostname          = each.key
    preserve_hostname = false
  })}"

  tags = {
    Name = each.key
    Role = each.value.role
  }
}
