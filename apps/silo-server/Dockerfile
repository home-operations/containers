# syntax=docker/dockerfile:1

# Upstream's image bundles PostgreSQL, Redis, and Meilisearch with s6.
ARG VERSION
FROM ghcr.io/silo-server/silo-server:${VERSION} AS upstream

# Separate stage to strip debug symbols, saves 55MB
FROM docker.io/library/debian:trixie-slim AS binaries
COPY --from=upstream /usr/local/bin/silo /usr/local/bin/node /out/
RUN apt-get update \
    && apt-get install -y --no-install-recommends binutils catatonit \
    && strip --strip-unneeded /out/*

# Keep debian version inline with upstream
FROM docker.io/library/debian:trixie-slim

ENV \
    HOME=/config \
    NODE_OPTIONS=--use-openssl-ca \
    ONEVPL_SEARCH_PATH=/opt/silo-ffmpeg/lib \
    SILO_PLUGIN_CACHE_DIR=/config/plugins

USER root

# Shared libraries, with the VA-API, Vulkan and OpenCL drivers
COPY --from=upstream --parents --exclude=**/perl* --exclude=**/systemd \
    /usr/lib/*-linux-gnu \
    /

# libvips and Intel's OpenCL compilers.
# libopencl-clang.so and libopencl-clang.so.14 are the same, only copy libopencl-clang.so
COPY --from=upstream --exclude=libopencl-clang.so.* --exclude=node_modules /usr/local/lib/ /usr/local/lib/

# FFmpeg, subtitle fonts, and Node.js to install Jellyfin Web for Compat.
COPY --from=upstream --parents /opt/silo-ffmpeg /
COPY --from=upstream --parents /usr/share/fonts /
COPY --from=upstream --parents /usr/local/lib/node_modules /
COPY --from=binaries /out/node /usr/local/bin/node
COPY --from=binaries /usr/bin/catatonit /usr/bin/catatonit

# Data and configuration of the libraries
COPY --from=upstream --parents \
    /etc/OpenCL* \
    /etc/fonts \
    /etc/ld.so.conf.d/silo*.conf \
    /etc/ssl \
    /usr/lib/ssl \
    /usr/local/share/doc/*/*LICENSE \
    /usr/local/share/doc/*/*COPYING \
    /usr/share/drirc.d \
    /usr/share/fontconfig \
    /usr/share/libdrm \
    /usr/share/libthai \
    /usr/share/mime \
    /usr/share/vulkan \
    /

# OCR for subtitles, database backups, and git and npm to install Jellyfin Web
COPY --from=upstream --parents \
    /usr/bin/git \
    /usr/bin/tesseract \
    /usr/lib/git-core \
    /usr/lib/postgresql/*/bin/pg_dump \
    /usr/lib/postgresql/*/bin/pg_restore \
    /usr/local/bin/ffmpeg \
    /usr/local/bin/ffprobe \
    /usr/local/bin/npm \
    /usr/local/bin/npx \
    /usr/share/ca-certificates \
    /usr/share/git-core \
    /usr/share/tesseract-ocr \
    /

# Index the copied libraries, and point Silo's default state directory to /config
RUN ldconfig \
    && install -d -o nobody -g nogroup /config \
    && ln -s /config /var/lib/silo

COPY --from=upstream /usr/share/silo /usr/share/silo
COPY --from=binaries /out/silo /usr/local/bin/silo

COPY . /

USER nobody:nogroup
WORKDIR /config
VOLUME ["/config"]

ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/silo"]
