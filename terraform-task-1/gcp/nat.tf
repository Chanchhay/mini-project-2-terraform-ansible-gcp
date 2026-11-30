resource "google_compute_router" "main" {
  name    = "devops-router"
  region  = var.region
  network = google_compute_network.main.id
}

resource "google_compute_address" "nat" {
  name   = "devops-nat-ip"
  region = var.region
}

resource "google_compute_router_nat" "main" {
  name   = "devops-nat"
  router = google_compute_router.main.name
  region = var.region

  nat_ip_allocate_option = "MANUAL_ONLY"

  nat_ips = [
    google_compute_address.nat.self_link
  ]

  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
