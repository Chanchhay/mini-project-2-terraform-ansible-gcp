locals {
  ssh_private_key = trimsuffix(
    pathexpand(var.ssh_key_path), ".pub"
  )

  jump_host = aws_instance.vm["machine01"].public_ip

  proxy_command = join(" ", [
    "ssh",
    "-o StrictHostKeyChecking=accept-new",
    "-i ${local.ssh_private_key}",
    "-W %h:%p",
    "${var.ssh_user}@${local.jump_host}"
  ])
}

resource "local_file" "inventory" {
  filename        = "${path.module}/../../ansible-task-2/inventory.aws.ini"
  file_permission = "0644"

  content = <<-EOT
%{for name, vm in aws_instance.vm~}
[${var.instances[name].role}]
${name} ansible_host=${name == "machine01" ? vm.public_ip : vm.private_ip} private_ip=${vm.private_ip}

%{endfor~}
[workers:children]
sonarqube
nexus

[workers:vars]
ansible_ssh_common_args='-o ProxyCommand="${local.proxy_command}"'

[all:vars]
ansible_user=${var.ssh_user}
EOT
}

resource "local_file" "ansible_config" {
  filename        = "${path.module}/../../ansible-task-2/ansible.cfg"
  file_permission = "0644"

  content = templatefile(
    "${path.module}/templates/ansible.cfg.tftpl",
    {
      ssh_private_key = local.ssh_private_key
    }
  )
}
