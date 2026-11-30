locals {
  ssh_private_key = trimsuffix(
    pathexpand(var.ssh_key_path), ".pub"
  )

  jump_host = google_compute_instance.vm["machine01"].network_interface[0].access_config[0].nat_ip

  proxy_command = join(" ", [
    "ssh",
    "-o StrictHostKeyChecking=no",
    "-o UserKnownHostsFile=/dev/null",
    "-i ${local.ssh_private_key}",
    "-W %h:%p",
    "${var.ssh_user}@${local.jump_host}"
  ])

  inventory_groups = {
    for name, vm in google_compute_instance.vm :
    var.instances[name].role => {
      name       = name
      public_ip  = var.instances[name].public_ip
      private_ip = vm.network_interface[0].network_ip

      address = try(
        vm.network_interface[0].access_config[0].nat_ip,
        vm.network_interface[0].network_ip
      )
    }...
  }
}

resource "local_file" "inventory" {
  filename        = "${path.module}/../../ansible-task-2/inventory.ini"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    ssh_user      = var.ssh_user
    groups        = local.inventory_groups
    proxy_command = local.proxy_command
  })
}

resource "local_file" "ansible_config" {
  filename        = "${path.module}/../../ansible-task-2/ansible.cfg"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/ansible.cfg.tftpl", {
    ssh_private_key = local.ssh_private_key
  })
}
