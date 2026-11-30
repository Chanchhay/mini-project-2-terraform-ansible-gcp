resource "google_compute_network" "main" {
  name                    = "devops-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name          = "devops-subnet"
  network       = google_compute_network.main.id
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
}

# Local machine -> All servers
resource "google_compute_firewall" "ssh" {
  name    = "devops-allow-ssh"
  network = google_compute_network.main.id

  source_ranges = [var.admin_cidr]
  target_tags   = ["devops"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# Machine01 -> Other servers
resource "google_compute_firewall" "internal_ssh" {
  name    = "devops-internal-ssh"
  network = google_compute_network.main.id

  source_tags = ["controller"]
  target_tags = ["devops"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "http" {
  name    = "devops-allow-http"
  network = google_compute_network.main.id

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["controller"]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
}

resource "google_compute_firewall" "proxy_to_workers" {
  name    = "devops-proxy-to-workers"
  network = google_compute_network.main.id

  source_tags = ["group-proxies"]
  target_tags = ["group-workers"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}
