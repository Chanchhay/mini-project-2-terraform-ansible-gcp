output "instances" {
  value = {
    for name, vm in aws_instance.vm :
    name => {
      public_ip  = vm.public_ip
      private_ip = vm.private_ip
    }
  }
}
