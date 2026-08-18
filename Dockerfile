# syntax=docker/dockerfile:1.10

# DigiSAC Forgejo/Gitea Actions job image
# Base atual: Node.js 26.7.0 + Debian 13 (Trixie) slim.
# Docker CLI atual: 29.7.2, incluindo Buildx e Compose.

FROM docker:29.7.2-cli AS docker_cli
FROM node:26.7.0-trixie-slim

LABEL org.opencontainers.image.title="DigiSAC Actions Job Image" \
      org.opencontainers.image.description="Imagem leve para checkout, Docker Buildx multiarch e push do DigiSAC" \
      org.opencontainers.image.vendor="DigitalSAC" \
      org.opencontainers.image.source="https://github.com/digitalsac/digisac-runner-image" \
      org.opencontainers.image.licenses="MIT"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    DOCKER_CLI_PLUGIN_EXTRA_DIRS=/usr/local/libexec/docker/cli-plugins \
    NPM_CONFIG_UPDATE_NOTIFIER=false \
    NPM_CONFIG_FUND=false \
    NPM_CONFIG_AUDIT=false

# Apenas ferramentas necessárias para os workflows do DigiSAC.
# Mantemos --no-install-recommends para reduzir tamanho e superfície de CVEs.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        git \
        git-lfs \
        gzip \
        jq \
        openssh-client \
        openssl \
        rsync \
        tar \
        unzip \
        xz-utils \
        zip \
        zstd \
    && git lfs install --system \
    && rm -rf /var/lib/apt/lists/*

# Docker CLI + plugins oficiais (Buildx e Compose) sem instalar daemon Docker.
COPY --from=docker_cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker_cli /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

# Compatibilidade com scripts que ainda usam docker-compose.
RUN ln -sf /usr/local/libexec/docker/cli-plugins/docker-compose /usr/local/bin/docker-compose \
    && node --version \
    && npm --version \
    && git --version \
    && docker --version \
    && docker buildx version \
    && docker compose version

WORKDIR /workspace

CMD ["bash"]
