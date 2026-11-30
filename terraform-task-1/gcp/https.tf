resource "google_compute_managed_ssl_certificate" "proxies" {
  name = "proxies-ssl-cert"

  managed {
    domains = [
      "sonarqube.kagea.site",
      "nexus.kagea.site"
    ]
  }
}

resource "google_compute_target_https_proxy" "proxies" {
  name    = "proxies-https-proxy"
  url_map = google_compute_url_map.http["proxies"].id

  ssl_certificates = [
    google_compute_managed_ssl_certificate.proxies.id
  ]
}

resource "google_compute_global_forwarding_rule" "https" {
  name = "proxies-https-forwarding-rule"

  target     = google_compute_target_https_proxy.proxies.id
  ip_address = google_compute_global_address.lb["proxies"].address

  port_range            = "443"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}
