#!/usr/bin/env bash
# status.sh - shows the state of the SIS containers, network, volume and database.
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

trap 'log "status.sh failed on line $LINENO"' ERR

container_state() {
    local state
    state="$(docker container inspect -f '{{.State.Status}}' "$1" 2>/dev/null)" || state="not created"
    echo "$state"
}

yes_no() { if "$@"; then echo "exists"; else echo "missing"; fi; }

main() {
    require_docker
    load_env

    echo "== Containers =="
    printf '  %-16s %s\n' "$DB_CONTAINER" "$(container_state "$DB_CONTAINER")"
    printf '  %-16s %s\n' "$APP_CONTAINER" "$(container_state "$APP_CONTAINER") (runs once per command)"

    echo "== Network =="
    printf '  %-16s %s\n' "$NETWORK_NAME" "$(yes_no network_exists "$NETWORK_NAME")"

    echo "== Volume =="
    printf '  %-16s %s\n' "$VOLUME_NAME" "$(yes_no volume_exists "$VOLUME_NAME")"

    echo "== Database =="
    if container_running "$DB_CONTAINER" &&
        docker exec "$DB_CONTAINER" pg_isready -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; then
        echo "  PostgreSQL is accepting connections"
    else
        echo "  PostgreSQL is not ready"
    fi

    echo "== Image =="
    if docker image inspect "$IMAGE" >/dev/null 2>&1; then
        echo "  $IMAGE is built"
    else
        echo "  $IMAGE is not built"
    fi
}

main "$@"
