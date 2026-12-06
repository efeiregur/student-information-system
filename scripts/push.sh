#!/usr/bin/env bash
# push.sh - pushes the application image to Docker Hub.
# Usage: ./scripts/push.sh [version]   e.g. ./scripts/push.sh v0.1
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

trap 'log "push.sh failed on line $LINENO. Did you run docker login?"' ERR

main() {
    require_docker
    load_env
    docker image inspect "$IMAGE" >/dev/null 2>&1 || die "Image $IMAGE not found. Run ./scripts/start.sh first."

    log "Pushing $IMAGE"
    docker push "$IMAGE"

    if [[ $# -ge 1 ]]; then
        local versioned="${DOCKERHUB_USER}/${IMAGE_NAME}:$1"
        docker tag "$IMAGE" "$versioned"
        log "Pushing $versioned"
        docker push "$versioned"
    fi
    log "Done: https://hub.docker.com/r/${DOCKERHUB_USER}/${IMAGE_NAME}"
}

main "$@"
