
resource "google_compute_network" "main" {
  name                    = "jenkins-lab-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name          = "jenkins-lab-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.main.id
}

# SSH from your local computer
resource "google_compute_firewall" "ssh_external" {
  name    = "allow-ssh-from-admin"
  network = google_compute_network.main.name

  direction     = "INGRESS"
  source_ranges = [var.admin_cidr]
  target_tags   = ["jenkins", "worker"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# SSH between machines inside the VPC
resource "google_compute_firewall" "ssh_internal" {
  name    = "allow-internal-ssh"
  network = google_compute_network.main.name

  direction     = "INGRESS"
  source_ranges = ["10.10.0.0/24"]
  target_tags   = ["jenkins", "worker"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# HTTP traffic from Google Cloud load balancer
resource "google_compute_firewall" "worker_http" {
  name    = "allow-load-balancer-http"
  network = google_compute_network.main.name

  direction = "INGRESS"

  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  target_tags = ["worker"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

# Jenkins web interface
resource "google_compute_firewall" "jenkins_web" {
  name    = "allow-jenkins-web"
  network = google_compute_network.main.name

  direction     = "INGRESS"
  source_ranges = [var.admin_cidr]
  target_tags   = ["jenkins"]

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }
}
