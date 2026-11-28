
resource "google_compute_instance_group" "workers" {
  name = "workers-instance-group"
  zone = var.zone

  instances = [
    google_compute_instance.vms["worker1"].self_link,
    google_compute_instance.vms["worker2"].self_link
  ]

  named_port {
    name = "http"
    port = 80
  }

  depends_on = [
    google_compute_instance.vms
  ]
}
