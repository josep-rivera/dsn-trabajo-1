resource "null_resource" "swarm_init" {
  depends_on = [aws_instance.manager]

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("${path.module}/../../aws-keys/dsn-laboratorios.pem")
    host        = aws_instance.manager.public_ip
  }

  provisioner "remote-exec" {
    inline = [
      "until systemctl is-active --quiet docker; do sleep 3; done",
      "sudo docker swarm init --advertise-addr ${aws_instance.manager.private_ip}",
      "sudo docker swarm join-token -q worker > /tmp/worker-token",
    ]
  }
}

resource "null_resource" "copy_compose" {
  depends_on = [null_resource.swarm_init]

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("${path.module}/../../aws-keys/dsn-laboratorios.pem")
    host        = aws_instance.manager.public_ip
  }

  provisioner "file" {
    source      = "${path.module}/../docker-compose.yml"
    destination = "/home/ec2-user/docker-compose.yml"
  }

  provisioner "file" {
    source      = "${path.module}/../nginx.conf"
    destination = "/home/ec2-user/nginx.conf"
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'MiPasswordSegura123' | sudo docker secret create db_password -",
      "sudo docker config create nginx_config /home/ec2-user/nginx.conf",
      "sudo docker stack deploy -c /home/ec2-user/docker-compose.yml techretail",
    ]
  }
}

resource "null_resource" "worker_join" {
  count      = 2
  depends_on = [null_resource.swarm_init]

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("${path.module}/../../aws-keys/dsn-laboratorios.pem")
    host        = aws_instance.worker[count.index].public_ip
  }

  provisioner "remote-exec" {
    inline = [
      "until systemctl is-active --quiet docker; do sleep 3; done",
    ]
  }

  provisioner "local-exec" {
    command = <<-EOT
      TOKEN=$(ssh -i ${path.module}/../../aws-keys/dsn-laboratorios.pem \
        -o StrictHostKeyChecking=no ec2-user@${aws_instance.manager.public_ip} \
        cat /tmp/worker-token)
      ssh -i ${path.module}/../../aws-keys/dsn-laboratorios.pem \
        -o StrictHostKeyChecking=no ec2-user@${aws_instance.worker[count.index].public_ip} \
        "sudo docker swarm join --token $TOKEN ${aws_instance.manager.private_ip}:2377"
    EOT
  }
}
