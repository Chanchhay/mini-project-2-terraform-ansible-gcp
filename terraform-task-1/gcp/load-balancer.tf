locals {
  lb_groups = {
    for name, group in var.groups :
    name => group
    if group.load_balancer
  }

  instance_groups = {
    for pair in setproduct(
      keys(var.groups),
      distinct([
        for vm in values(var.instances) :
        coalesce(vm.zone, var.zone)
      ])
    ) :
    "${pair[0]}-${pair[1]}" => {
      group = pair[0]
      zone  = pair[1]
    }
    if anytrue([
      for vm in values(var.instances) :
      vm.group == pair[0] &&
      coalesce(vm.zone, var.zone) == pair[1]
    ])
  }
}
resource "google_compute_instance_group" "group" {
  for_each = local.instance_groups

  name = each.key
  zone = each.value.zone

  instances = [
    for name, vm in google_compute_instance.vm :
    vm.self_link
    if var.instances[name].group == each.value.group &&
    vm.zone == each.value.zone
  ]

  named_port {
    name = "http"
    port = var.groups[each.value.group].port
  }
}

resource "google_compute_firewall" "lb" {
  for_each = local.lb_groups

  name    = "allow-lb-${each.key}"
  network = google_compute_network.main.id

  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  target_tags = ["group-${each.key}"]

  allow {
    protocol = "tcp"
    ports    = [tostring(each.value.port)]
  }
}

resource "google_compute_health_check" "http" {
  for_each = local.lb_groups

  name = "${each.key}-health-check"

  http_health_check {
    port         = each.value.port
    request_path = each.value.health_path
  }
}

resource "google_compute_backend_service" "http" {
  for_each = local.lb_groups

  name                  = "${each.key}-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  health_checks = [
    google_compute_health_check.http[each.key].id
  ]

  dynamic "backend" {
    for_each = {
      for name, group in local.instance_groups :
      name => group
      if group.group == each.key
    }

    content {
      group = google_compute_instance_group.group[backend.key].self_link

      balancing_mode  = "UTILIZATION"
      capacity_scaler = 1
    }
  }
}

resource "google_compute_url_map" "http" {
  for_each = local.lb_groups

  name            = "${each.key}-url-map"
  default_service = google_compute_backend_service.http[each.key].id
}

resource "google_compute_target_http_proxy" "http" {
  for_each = local.lb_groups

  name    = "${each.key}-proxy"
  url_map = google_compute_url_map.http[each.key].id
}

resource "google_compute_global_address" "lb" {
  for_each = local.lb_groups

  name = "${each.key}-lb-ip"
}

resource "google_compute_global_forwarding_rule" "http" {
  for_each = local.lb_groups

  name                  = "${each.key}-forwarding-rule"
  target                = google_compute_target_http_proxy.http[each.key].id
  ip_address            = google_compute_global_address.lb[each.key].address
  port_range            = "80"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}
