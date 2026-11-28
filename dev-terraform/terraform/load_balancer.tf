
# GLOBAL IP ADDRESS

resource "google_compute_global_address" "lb_ip" {
  name = "workers-load-balancer-ip"
}

# HEALTH CHECK

resource "google_compute_health_check" "workers" {
  name = "workers-health-check"

  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port         = 80
    request_path = "/"
  }
}

# BACKEND SERVICE

resource "google_compute_backend_service" "workers" {
  name                  = "workers-backend-service"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  timeout_sec = 10

  health_checks = [
    google_compute_health_check.workers.id
  ]

  backend {
    group           = google_compute_instance_group.workers.id
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

# URL MAP

resource "google_compute_url_map" "workers" {
  name            = "workers-url-map"
  default_service = google_compute_backend_service.workers.id
}

# HTTP PROXY

resource "google_compute_target_http_proxy" "workers" {
  name    = "workers-http-proxy"
  url_map = google_compute_url_map.workers.id
}

# GLOBAL FORWARDING RULE

resource "google_compute_global_forwarding_rule" "workers" {
  name                  = "workers-forwarding-rule"
  target                = google_compute_target_http_proxy.workers.id
  ip_address            = google_compute_global_address.lb_ip.address
  port_range            = "80"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}
