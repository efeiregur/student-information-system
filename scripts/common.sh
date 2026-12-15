#!/usr/bin/env bash
# common.sh - shared settings and helpers for the SIS scripts.
# This file is sourced by the other scripts, not run directly.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$PROJECT_ROOT/.env"

log() { echo "[$(basename "$0" .sh)] $*"; }
die() { log "ERROR: $*" >&2; exit 1; }

load_env() {
    [[ -f "$ENV_FILE" ]] || die ".env not found. Run: cp .env.example .env"
    set -a
    # shellcheck source=/dev/null
    source "$ENV_FILE"
    set +a
    export IMAGE="${DOCKERHUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
}

require_docker() {
    command -v docker >/dev/null 2>&1 || die "docker is not installed"
    docker info >/dev/null 2>&1 || die "cannot talk to Docker. Is the Docker daemon running?"
}

network_exists()    { docker network inspect "$1" >/dev/null 2>&1; }
volume_exists()     { docker volume inspect "$1" >/dev/null 2>&1; }
container_exists()  { docker container inspect "$1" >/dev/null 2>&1; }
container_running() { [[ "$(docker container inspect -f '{{.State.Running}}' "$1" 2>/dev/null)" == "true" ]]; }
