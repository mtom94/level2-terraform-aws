terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}

provider "aws" {
  region = "ap-south-2"
}

# Get latest AMI
data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# SSH Key Pair
resource "aws_key_pair" "meera_key" {
  key_name   = "meera-devops-key"
  public_key = file("~/.ssh/meera-devops-key.pub")
}

# Security Group
resource "aws_security_group" "web_sg" {
  name_prefix = "Meera-web-sg"

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "Meera-Web-SG" }
}

# EC2 Instance
resource "aws_instance" "meera_web" {
  ami                    = data.aws_ssm_parameter.al2023_ami.value
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.meera_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    dnf update -y
    dnf install docker -y
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user
    echo "Docker installed successfully at $(date)" > /home/ec2-user/docker-status.txt
  EOF
  )

  tags = {
    Name = "Meera-Day2-Server"
  }
}

output "instance_public_ip" {
  value = aws_instance.meera_web.public_ip
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/meera-devops-key ec2-user@${aws_instance.meera_web.public_ip}"
}
