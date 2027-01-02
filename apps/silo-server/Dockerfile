# syntax=docker/dockerfile:1

# Upstream's image bundles PostgreSQL, Redis, and Meilisearch with s6.
ARG VERSION
FROM ghcr.io/silo-server/silo-server:${VERSION} AS upstream

# Separate stage to strip debug symbols, saves 55MB
FROM docker.io/library/debian:trixie-slim AS binaries
RUN apt-get update \
    && apt-get install -y --no-install-recommends binutils catatonit
RUN --mount=from=upstream,target=/upstream \
    mkdir /out \
    && strip --strip-unneeded -o /out/node /upstream/usr/local/bin/node \
    && strip --strip-unneeded -o /out/silo /upstream/usr/local/bin/silo

# Keep debian version inline with upstream
FROM docker.io/library/debian:trixie-slim

ENV \
    HOME=/config \
    NODE_OPTIONS=--use-openssl-ca \
    ONEVPL_SEARCH_PATH=/opt/silo-ffmpeg/lib \
    SILO_PLUGIN_CACHE_DIR=/config/plugins

USER root

# --link keeps each layer reusable when an earlier one changes, so updates download less

# Shared libraries, with the VA-API, Vulkan and OpenCL drivers.
# Nothing here links ICU, libperl, libhwy_contrib or jemalloc.
COPY --link --from=upstream --parents --exclude=**/perl* --exclude=**/systemd \
    --exclude=**/libicu* --exclude=**/libperl* --exclude=**/libhwy_contrib* --exclude=**/libjemalloc* \
    /usr/lib/*-linux-gnu \
    /

# libvips and Intel's OpenCL compilers.
# libopencl-clang.so and libopencl-clang.so.14 are the same, only copy libopencl-clang.so
COPY --link --from=upstream --exclude=libopencl-clang.so.* --exclude=node_modules /usr/local/lib/ /usr/local/lib/

# FFmpeg, subtitle fonts, and Node.js to install Jellyfin Web for Compat.
COPY --link --from=upstream --parents /opt/silo-ffmpeg /
COPY --link --from=upstream --parents /usr/share/fonts /
COPY --link --from=upstream --parents /usr/local/lib/node_modules /
COPY --link --from=binaries /out/node /usr/local/bin/node
COPY --link --from=binaries /usr/bin/catatonit /usr/bin/catatonit

# Data and configuration of the libraries
# The snakeoil certificate is for upstream's bundled PostgreSQL server, and changes in each release.
COPY --link --from=upstream --parents \
    --exclude=**/*snakeoil* \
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
COPY --link --from=upstream --parents \
    --exclude=**/git-daemon --exclude=**/git-http-backend --exclude=**/git-http-push \
    --exclude=**/git-imap-send --exclude=**/git-shell --exclude=**/scalar \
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

# WORKDIR above the files that change in each release so the builder doesn't unpack every layer.
WORKDIR /config

COPY --link --from=upstream /usr/share/silo /usr/share/silo
COPY --link --from=binaries /out/silo /usr/local/bin/silo

USER nobody:nogroup
VOLUME ["/config"]

ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/silo"]
