data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  docker_install = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y docker
    systemctl enable docker
    systemctl start docker
    usermod -aG docker ec2-user
  EOF
}

resource "aws_instance" "manager" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t2.micro"
  key_name                    = aws_key_pair.dsn.key_name
  subnet_id                   = "subnet-01b0a559e8e52c4bb"
  vpc_security_group_ids      = [aws_security_group.swarm.id]
  associate_public_ip_address = true

  user_data = local.docker_install

  tags = {
    Name    = "swarm-manager"
    Role    = "manager"
    Project = "DSN-Trabajo1"
  }
}

resource "aws_instance" "worker" {
  count                       = 2
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t2.micro"
  key_name                    = aws_key_pair.dsn.key_name
  subnet_id                   = "subnet-01b0a559e8e52c4bb"
  vpc_security_group_ids      = [aws_security_group.swarm.id]
  associate_public_ip_address = true

  user_data = local.docker_install

  tags = {
    Name    = "swarm-worker-${count.index + 1}"
    Role    = "worker"
    Project = "DSN-Trabajo1"
  }
}
