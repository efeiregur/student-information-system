#!/usr/bin/env bash
# reset.sh - removes the containers, the network and the volume.
# This deletes the database data. Use stop.sh if you want to keep it.
# Usage: ./scripts/reset.sh [-f|--force]
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

trap 'log "reset.sh failed on line $LINENO"' ERR

confirm() {
    if [[ "${1:-}" == "-f" || "${1:-}" == "--force" ]]; then
        return 0
    fi
    local answer
    read -r -p "This deletes all data in volume $VOLUME_NAME. Continue? [y/N] " answer
    [[ "$answer" == "y" || "$answer" == "Y" ]]
}

remove_container() {
    if container_exists "$1"; then
        docker rm -f "$1" >/dev/null
        log "Removed container $1"
    else
        log "Container $1 not found, skipping"
    fi
}

remove_network() {
    if network_exists "$NETWORK_NAME"; then
        docker network rm "$NETWORK_NAME" >/dev/null
        log "Removed network $NETWORK_NAME"
    else
        log "Network $NETWORK_NAME not found, skipping"
    fi
}

remove_volume() {
    if volume_exists "$VOLUME_NAME"; then
        docker volume rm "$VOLUME_NAME" >/dev/null
        log "Removed volume $VOLUME_NAME"
    else
        log "Volume $VOLUME_NAME not found, skipping"
    fi
}

main() {
    require_docker
    load_env

    if ! confirm "${1:-}"; then
        log "Cancelled, nothing was removed"
        exit 0
    fi

    remove_container "$APP_CONTAINER"
    remove_container "$DB_CONTAINER"
    remove_network
    remove_volume
    log "Everything is removed. Run ./scripts/start.sh for a fresh system."
}

main "$@"
