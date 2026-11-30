variable "region" {
  type    = string
  default = "ap-southeast-1"
}

variable "admin_cidrs" {
  type        = list(string)
  description = "Trusted public IP addresses"
}

variable "ssh_user" {
  type    = string
  default = "ubuntu"
}

variable "ssh_key_path" {
  type = string
}

variable "instances" {
  type = map(object({
    instance_type = string
    role          = string
    disk_size     = optional(number, 30)
  }))
}

variable "ami_id" {
  type        = string
  description = "Ubuntu 24.04 AMD64 AMI ID"
}
