data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"]

  filter {
    name   = "name"
    values = ["debian-11-amd64-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
resource "aws_instance" "cheap_worker" {
  ami                         = data.aws_ami.debian.id
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  key_name                    = aws_key_pair.debian.key_name
  vpc_security_group_ids      = [aws_security_group.ssh.id, aws_security_group.http.id]
  subnet_id                   = aws_subnet.subnet.id
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  user_data= <<-EOF
    #!/bin/bash
    set -e

    apt update -y
    apt install -y nginx awscli

    systemctl start nginx
    systemctl enable nginx

    # Pull static files from S3
    aws s3 sync s3://mini-projects-marotta/ /var/www/html/

    # Fix permissions
    chown -R www-data:www-data /var/www/html

    systemctl restart nginx
    EOF
}
