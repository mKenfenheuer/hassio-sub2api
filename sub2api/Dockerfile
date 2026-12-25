ARG BUILD_FROM=ghcr.io/hassio-addons/base:22.0.0
ARG SUB2API_VERSION=0.2.32

# -----------------------------------------------------------------------------
# Upstream Sub2API image.
# The server is a static CGO_ENABLED=0 Go binary with the frontend embedded, so
# it can simply be lifted out of the official image instead of rebuilding the
# Go + pnpm toolchain here. The tag is a multi-arch manifest (amd64/arm64), so
# this resolves to the matching architecture during an add-on build.
# -----------------------------------------------------------------------------
# hadolint ignore=DL3006
FROM weishaw/sub2api:${SUB2API_VERSION} AS upstream

# -----------------------------------------------------------------------------
# Add-on image
# -----------------------------------------------------------------------------
# hadolint ignore=DL3006
FROM ${BUILD_FROM}

# Alpine keeps the PostgreSQL binaries in a versioned libexec directory rather
# than on PATH. Sub2API shells out to pg_dump for its backup feature, so the
# directory is added to PATH instead of relying on the dispatch wrappers.
ENV \
    PG_BIN=/usr/libexec/postgresql18 \
    PATH="/usr/libexec/postgresql18:${PATH}" \
    LANG="C.UTF-8"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Bundled PostgreSQL 18 + Valkey (Redis-compatible) so the add-on is
# self-contained. Valkey 9 ships its Lua engine as a separate module
# (valkey-lua); Sub2API needs it for EVAL-based rate limiting. Both listen on 127.0.0.1 only and are skipped entirely when
# the user points the add-on at an external server.
# hadolint ignore=DL3018
RUN \
    apk add --no-cache \
        ca-certificates \
        curl \
        openssl \
        postgresql18 \
        postgresql18-client \
        su-exec \
        tzdata \
        valkey \
        valkey-cli \
        valkey-lua \
    && rm -rf /var/cache/apk/*

WORKDIR /app

# The pricing fallback file is resolved relative to the working directory
# (./resources/model-pricing/...), so /app must stay the CWD for the server.
COPY --from=upstream /app/sub2api /app/sub2api
COPY --from=upstream /app/resources /app/resources

# Copy root filesystem
COPY rootfs /

# Health check
HEALTHCHECK --start-period=60s \
    CMD curl --fail http://127.0.0.1:8080/health || exit 1

# Build arguments
ARG BUILD_ARCH
ARG BUILD_DATE
ARG BUILD_DESCRIPTION
ARG BUILD_NAME
ARG BUILD_REF
ARG BUILD_REPOSITORY
ARG BUILD_VERSION

# Labels
LABEL \
    io.hass.name="${BUILD_NAME}" \
    io.hass.description="${BUILD_DESCRIPTION}" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    io.hass.version=${BUILD_VERSION} \
    org.opencontainers.image.title="${BUILD_NAME}" \
    org.opencontainers.image.description="${BUILD_DESCRIPTION}" \
    org.opencontainers.image.source="https://github.com/${BUILD_REPOSITORY}" \
    org.opencontainers.image.licenses="MIT" \
    org.opencontainers.image.created=${BUILD_DATE} \
    org.opencontainers.image.revision=${BUILD_REF} \
    org.opencontainers.image.version=${BUILD_VERSION}
