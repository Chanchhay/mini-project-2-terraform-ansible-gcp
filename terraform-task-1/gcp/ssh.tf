resource "terraform_data" "controller_ssh" {
  triggers_replace = google_compute_instance.vm["machine01"].id

  connection {
    type = "ssh"
    user = "ubuntu"

    host = google_compute_instance.vm["machine01"].network_interface[0].access_config[0].nat_ip

    private_key = file(trimsuffix(pathexpand(var.ssh_key_path), ".pub"))
  }

  provisioner "remote-exec" {
    inline = [
      "mkdir -p ~/.ssh",
      "chmod 700 ~/.ssh"
    ]
  }

  provisioner "file" {
    source      = trimsuffix(pathexpand(var.ssh_key_path), ".pub")
    destination = "/home/ubuntu/.ssh/devops"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod 600 ~/.ssh/devops"
    ]
  }
}
