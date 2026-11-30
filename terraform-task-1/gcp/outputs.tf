output "instances" {
  value = {
    for name, vm in google_compute_instance.vm :
    name => {
      public_ip  = try(vm.network_interface[0].access_config[0].nat_ip, null)
      private_ip = vm.network_interface[0].network_ip
    }
  }
}

output "load_balancers" {
  value = {
    for name, lb in google_compute_global_address.lb :
    name => lb.address
  }
}
