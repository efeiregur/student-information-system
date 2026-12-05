#!/usr/bin/env bash
# start.sh - starts the Student Information System.
# Creates the network and volume, starts PostgreSQL, waits until it is ready,
# builds the app image and runs the app container. Safe to run more than once.
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

on_exit() {
    local code=$?
    if [[ $code -ne 0 ]]; then
        log "start.sh failed (exit code $code). Check with ./scripts/status.sh"
    fi
}
trap on_exit EXIT

create_network() {
    if network_exists "$NETWORK_NAME"; then
        log "Network $NETWORK_NAME already exists"
    else
        docker network create --driver bridge "$NETWORK_NAME" >/dev/null
        log "Created network $NETWORK_NAME"
    fi
}

create_volume() {
    if volume_exists "$VOLUME_NAME"; then
        log "Volume $VOLUME_NAME already exists"
    else
        docker volume create "$VOLUME_NAME" >/dev/null
        log "Created volume $VOLUME_NAME"
    fi
}

main() {
    require_docker
    load_env
    create_network
    create_volume
    log "TODO: start PostgreSQL container ${DB_CONTAINER}"
    log "TODO: wait for database with pg_isready"
    log "TODO: build image ${IMAGE}"
    log "TODO: run application container ${APP_CONTAINER}"
}

main "$@"
