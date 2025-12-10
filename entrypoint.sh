#!/bin/bash
set -e

DB_PATH="/pb_data/data.db"

log_info() { echo "[INFO] $1"; }
log_success() { echo "[SUCCESS] $1"; }
log_warn() { echo "[WARN] $1"; }

check_env() {
    local missing=0
    for var in LITESTREAM_ACCESS_KEY_ID LITESTREAM_SECRET_ACCESS_KEY LITESTREAM_ENDPOINT LITESTREAM_BUCKET; do
        if [ -z "${!var}" ]; then
            log_warn "Variable $var not set"
            missing=1
        fi
    done
    
    if [ $missing -eq 1 ]; then
        log_warn "Missing R2 variables. Starting without Litestream backup..."
        exec pocketbase serve --http=0.0.0.0:8090 \
            --dir=/pb_data \
            --hooksDir=/pb_hooks \
            --migrationsDir=/pb_migrations \
            --publicDir=/pb_public
    fi
}

restore_if_needed() {
    if [ -f "$DB_PATH" ]; then
        log_info "Existing database found"
        return 0
    fi
    
    log_info "Attempting restore from R2..."
    
    if litestream restore -if-replica-exists -config /etc/litestream.yml "$DB_PATH"; then
        log_success "Database restored from R2"
    else
        log_warn "No backup found, new database will be created"
    fi
}

log_info "=== PocketBase + Litestream ==="
log_info "Hooks dir: /pb_hooks ($(ls -1 /pb_hooks 2>/dev/null | wc -l) files)"
log_info "Migrations dir: /pb_migrations ($(ls -1 /pb_migrations 2>/dev/null | wc -l) files)"
log_info "Public dir: /pb_public ($(ls -1 /pb_public 2>/dev/null | wc -l) files)"

check_env
restore_if_needed

log_info "Starting Litestream + PocketBase..."
exec litestream replicate -config /etc/litestream.yml -exec "pocketbase serve --http=0.0.0.0:8090 --dir=/pb_data --hooksDir=/pb_hooks --migrationsDir=/pb_migrations --publicDir=/pb_public"
