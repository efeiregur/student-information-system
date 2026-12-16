#!/usr/bin/env bash
# start.sh - starts the Student Information System.
# Creates the network and volume, starts PostgreSQL, waits until it is ready,
# builds the app image and runs the app container. Safe to run more than once.
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Remember what this run created, so a failed run can undo only its own work.
created_network=false
created_db=false

on_exit() {
    local code=$?
    if [[ $code -ne 0 ]]; then
        log "start.sh failed (exit code $code), cleaning up"
        if [[ "$created_db" == true ]]; then
            docker rm -f "$DB_CONTAINER" >/dev/null 2>&1 || true
            log "Removed container $DB_CONTAINER"
        fi
        if [[ "$created_network" == true ]]; then
            docker network rm "$NETWORK_NAME" >/dev/null 2>&1 || true
            log "Removed network $NETWORK_NAME"
        fi
        log "Volume and existing resources were kept. Check with ./scripts/status.sh"
    fi
}
trap on_exit EXIT

create_network() {
    if network_exists "$NETWORK_NAME"; then
        log "Network $NETWORK_NAME already exists"
    else
        docker network create --driver bridge "$NETWORK_NAME" >/dev/null
        created_network=true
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

start_database() {
    if container_running "$DB_CONTAINER"; then
        log "Database container $DB_CONTAINER is already running"
    elif container_exists "$DB_CONTAINER"; then
        docker start "$DB_CONTAINER" >/dev/null
        log "Started existing container $DB_CONTAINER"
    else
        docker run -d \
            --name "$DB_CONTAINER" \
            --network "$NETWORK_NAME" \
            -v "$VOLUME_NAME:/var/lib/postgresql" \
            -e POSTGRES_USER="$POSTGRES_USER" \
            -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
            -e POSTGRES_DB="$POSTGRES_DB" \
            postgres:latest >/dev/null
        created_db=true
        log "Created and started $DB_CONTAINER"
    fi
}

wait_for_database() {
    local tries=60
    log "Waiting for PostgreSQL to be ready..."
    for ((i = 1; i <= tries; i++)); do
        if docker exec "$DB_CONTAINER" pg_isready -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; then
            log "PostgreSQL is ready (after ${i}s)"
            return 0
        fi
        sleep 1
    done
    die "PostgreSQL was not ready after ${tries}s"
}

apply_schema() {
    local schema="$PROJECT_ROOT/sql/schema.sql"
    [[ -f "$schema" ]] || die "Schema file not found: $schema"
    log "Applying database schema"
    docker exec -i "$DB_CONTAINER" \
        psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
        < "$schema" >/dev/null
    log "Schema is ready"
}

build_image() {
    log "Building image $IMAGE"
    docker build -t "$IMAGE" "$PROJECT_ROOT"
}

run_app() {
    log "Running app container $APP_CONTAINER"
    docker run --rm \
        --name "$APP_CONTAINER" \
        --network "$NETWORK_NAME" \
        --env-file "$ENV_FILE" \
        -e DB_HOST="$DB_CONTAINER" \
        -e SIS_LOG_FILE=/app/logs/sis.log \
        -v "$PROJECT_ROOT/logs:/app/logs" \
        "$IMAGE" list
}

main() {
    require_docker
    load_env
    create_network
    create_volume
    start_database
    wait_for_database
    apply_schema
    build_image
    run_app
    log "System is up. Run commands with ./sis <command>"
}

main "$@"
