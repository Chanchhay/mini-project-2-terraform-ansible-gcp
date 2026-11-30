terraform {
  required_version = ">= 1.9.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_instance" "vm" {
  for_each = var.instances

  name         = each.key
  machine_type = each.value.machine_type
  zone         = coalesce(each.value.zone, var.zone)

  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = each.value.disk_size
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main.id

    dynamic "access_config" {
      for_each = each.value.public_ip ? [1] : []

      content {}
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_key_path)))}"

    block-project-ssh-keys = "TRUE"
    enable-oslogin         = "FALSE"
  }

  tags = compact([
    "devops",
    each.key == "machine01" ? "controller" : "",
    each.value.group != null ? "group-${each.value.group}" : ""
  ])

  labels = {
    role = each.value.role
  }
}
