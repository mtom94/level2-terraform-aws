terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}

provider "aws" {
  region = "ap-south-2"   # Hyderabad region
}

# Get latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Create EC2 Instance
resource "aws_instance" "web_dev" {
  ami           = data.aws_ssm_parameter.al2023_ami.value
  instance_type = "t3.micro"

  tags = {
    Name        = "Meera-Day1-Server"
    Project     = "DevOps-Learning"
    Owner       = "Meera"
  }
}

# Output the public IP
output "instance_public_ip" {
  value = aws_instance.web_dev.public_ip
}

output "instance_id" {
  value = aws_instance.web_dev.id
}
EOF