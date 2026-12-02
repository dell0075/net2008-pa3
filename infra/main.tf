terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}
provider "docker" {}

resource "docker_network" "network" {
  name = "pa3-net"
}

resource "docker_volume" "output" {
  name = "pa3-out"
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = "net2008-pa3:1.0"
  must_run = false

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  mounts {
    target = "/out"
    source = docker_volume.output.name
    type   = "volume"
  }

  mounts {
    target    = "/data"
    source    = abspath("${path.module}/../data")
    type      = "bind"
    read_only = true
  }

  command = ["/data/access.log", "/out"]
}

resource "docker_container" "report" {
  name    = "pa3-report"
  image   = "debian:bookworm-slim"
  command = ["sleep", "infinity"]

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  networks_advanced {
    name = docker_network.network.name
  }

  mounts {
    target = "/out"
    source = docker_volume.output.name
    type   = "volume"
  }

  ports {
    internal = 80
    external = var.report_port
  }
}

