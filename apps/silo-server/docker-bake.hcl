target "docker-metadata-action" {}

variable "APP" {
  default = "silo-server"
}

variable "VERSION" {
  // renovate: datasource=docker depName=ghcr.io/silo-server/silo-server
  default = "0.24.4"
}

variable "SOURCE" {
  default = "https://github.com/Silo-Server/silo-server"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
  }
  labels = {
    "org.opencontainers.image.source" = "${SOURCE}"
  }
}

target "image-local" {
  inherits = ["image"]
  output = ["type=docker"]
  tags = ["${APP}:${VERSION}"]
}

target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
