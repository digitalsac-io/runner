#!/usr/bin/env bash
set -Eeuo pipefail

REGISTRY="${REGISTRY:-ghcr.io/digitalsac}"
IMAGE_NAME="${IMAGE_NAME:-digisac-job}"
VERSION="${VERSION:-1.0.0}"
PLATFORMS="${PLATFORMS:-linux/amd64,linux/arm64}"
BUILDER="${BUILDER:-digisac-runner-image}"

IMAGE="${REGISTRY}/${IMAGE_NAME}"

if ! docker buildx inspect "$BUILDER" >/dev/null 2>&1; then
  docker buildx create --name "$BUILDER" --driver docker-container --use
else
  docker buildx use "$BUILDER"
fi

docker buildx inspect --bootstrap

docker buildx build \
  --platform "$PLATFORMS" \
  --pull \
  --provenance=true \
  --sbom=true \
  --tag "${IMAGE}:${VERSION}" \
  --tag "${IMAGE}:latest" \
  --push \
  .

echo "Publicado:"
echo "  ${IMAGE}:${VERSION}"
echo "  ${IMAGE}:latest"
