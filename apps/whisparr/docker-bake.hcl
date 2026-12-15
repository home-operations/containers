target "docker-metadata-action" {}

variable "APP" {
  default = "whisparr"
}

variable "RELEASE_TAG" {
  // renovate: datasource=github-releases depName=Whisparr/Whisparr versioning=regex:^v(?<major>\d+)\.(?<minor>\d+)\.(?<patch>\d+)-develop\.(?<build>\d+)$
  default = "v2.3.0-develop.453"
}

variable "VERSION" {
  // Whisparr maps vX.Y.Z-develop.N to X.Y.Z.N; app-versions would cut the tag to X.Y.Z, so every build would share one image tag.
  default = regex_replace(RELEASE_TAG, "^v(\\d+\\.\\d+\\.\\d+)-develop\\.(\\d+)$", "$1.$2")
}

variable "SOURCE" {
  default = "https://github.com/Whisparr/Whisparr"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    RELEASE_TAG = "${RELEASE_TAG}"
    VERSION     = "${VERSION}"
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
