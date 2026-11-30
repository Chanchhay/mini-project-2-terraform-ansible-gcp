variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "zone" {
  type = string
}

variable "ssh_user" {
  type    = string
  default = "ubuntu"
}

variable "ssh_key_path" {
  type = string
}

variable "admin_cidr" {
  type = string
}

variable "instances" {
  type = map(object({
    machine_type = string
    role         = string
    disk_size    = optional(number, 50)
    group        = optional(string)
    zone         = optional(string)
    public_ip    = optional(bool, true)
  }))

  validation {
    condition = alltrue([
      for vm in values(var.instances) :
      vm.group == null ? true : contains(keys(var.groups), vm.group)
    ])

    error_message = "Each assigned group must exist in the groups map."
  }
}

variable "groups" {
  type = map(object({
    port          = optional(number, 80)
    load_balancer = optional(bool, false)
    health_path   = optional(string, "/")
  }))

  default = {}
}
