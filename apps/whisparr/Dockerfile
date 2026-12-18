# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.24
ARG RELEASE_TAG
ARG TARGETARCH
ARG VENDOR
ARG VERSION

# krb5 on musl isn't thread-safe and Npgsql's default GSS probe segfaults on it (exit 139).
ENV COMPlus_EnableDiagnostics=0 \
    PGGSSENCMODE=disable \
    WHISPARR__UPDATE__BRANCH=v2-develop

USER root
WORKDIR /app

RUN \
    apk add --no-cache --upgrade \
        bash \
        ca-certificates \
        catatonit \
        coreutils \
        curl \
        icu-libs \
        jq \
        krb5-libs \
        libintl \
        nano \
        sqlite-libs \
        tzdata \
    && mkdir -p /app/bin \
    && curl -fsSL "https://github.com/Whisparr/Whisparr/releases/download/${RELEASE_TAG}/Whisparr.${RELEASE_TAG#v}.linux-musl-${TARGETARCH/amd64/x64}.tar.gz" \
        | tar xzf - -C /app/bin --strip-components=1 \
    && printf "UpdateMethod=docker\nBranch=%s\nPackageVersion=%s\nPackageAuthor=[%s](https://github.com/%s)\n" "${WHISPARR__UPDATE__BRANCH}" "${VERSION}" "${VENDOR}" "${VENDOR}" > /app/package_info \
    && chown -R root:root /app && chmod -R 755 /app \
    && rm -rf /tmp/* /app/bin/Whisparr.Update

COPY . /

USER nobody:nogroup
WORKDIR /config
VOLUME ["/config"]

ENTRYPOINT ["/usr/bin/catatonit", "--", "/entrypoint.sh"]

LABEL org.opencontainers.image.source="https://github.com/Whisparr/Whisparr"
