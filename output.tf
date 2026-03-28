output "instance_public_ip" {
  value = aws_instance.cheap_worker.public_ip
}

output "ssh_command" {
  value = "ssh -i ./id_rsa admin@${aws_instance.cheap_worker.public_ip}"
}