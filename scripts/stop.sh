#!/usr/bin/env bash
# stop.sh - stops and removes the containers and the network.
# The volume is kept, so the data survives. Use reset.sh to delete it.
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

trap 'log "stop.sh failed on line $LINENO"' ERR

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

main() {
    require_docker
    load_env
    remove_container "$APP_CONTAINER"
    remove_container "$DB_CONTAINER"
    remove_network
    log "Volume $VOLUME_NAME is kept (use ./scripts/reset.sh to delete the data)"
}

main "$@"
