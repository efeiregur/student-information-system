#!/usr/bin/env bash
# stop.sh - stops and removes the containers and the network
# Week 1: skeleton only. Docker steps are filled in during Week 2.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$PROJECT_ROOT/.env"

log() { echo "[stop] $*"; }

trap 'log "ERROR: stop.sh failed on line $LINENO"' ERR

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
    log "TODO: stop and remove ${APP_CONTAINER}"
    log "TODO: stop and remove ${DB_CONTAINER}"
    log "TODO: remove network ${NETWORK_NAME}"
    log "Volume ${VOLUME_NAME} is kept (use reset.sh to delete data)"
}

main "$@"
