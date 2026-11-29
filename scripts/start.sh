#!/usr/bin/env bash
# start.sh - starts the Student Information System
# Week 1: skeleton only. Docker steps are filled in during Week 2.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$PROJECT_ROOT/.env"

log() { echo "[start] $*"; }

cleanup() {
    local exit_code=$?
    if [[ $exit_code -ne 0 ]]; then
        log "ERROR: start.sh failed (exit code $exit_code)"
    fi
}
trap cleanup EXIT

load_env() {
    if [[ ! -f "$ENV_FILE" ]]; then
        log "ERROR: .env not found. Run: cp .env.example .env"
        exit 1
    fi
    set -a
    # shellcheck source=/dev/null
    source "$ENV_FILE"
    set +a
}

main() {
    load_env
    log "TODO: create network ${NETWORK_NAME} (if missing)"
    log "TODO: create volume ${VOLUME_NAME} (if missing)"
    log "TODO: start PostgreSQL container ${DB_CONTAINER}"
    log "TODO: wait for database with pg_isready"
    log "TODO: build image ${DOCKERHUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
    log "TODO: run application container ${APP_CONTAINER}"
}

main "$@"
