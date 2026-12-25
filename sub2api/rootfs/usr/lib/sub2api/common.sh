#!/usr/bin/env bash
# ==============================================================================
# Home Assistant Add-on: Sub2API
# Shared paths and helpers for the add-on services.
# ==============================================================================

readonly SUB2API_DATA_DIR=/data/sub2api
readonly SUB2API_SECRETS_FILE=/data/secrets.env
readonly PGDATA=/data/postgres
readonly PGSOCKET_DIR=/run/postgresql
readonly VALKEY_DATA_DIR=/data/valkey
readonly VALKEY_SOCKET_PORT=6379
readonly VALKEY_LUA_MODULE=/usr/lib/valkey/modules/lua.so

# Bundled database defaults. These are only reachable from inside the add-on
# container (both daemons bind to 127.0.0.1), never from the host network.
readonly BUNDLED_DB_HOST=127.0.0.1
readonly BUNDLED_DB_PORT=5432
readonly BUNDLED_DB_USER=sub2api
readonly BUNDLED_DB_NAME=sub2api
readonly BUNDLED_REDIS_HOST=127.0.0.1
readonly BUNDLED_REDIS_PORT=6379

# Returns success when the user configured an external PostgreSQL server.
sub2api::uses_external_postgres() {
    bashio::config.has_value 'database_host'
}

# Returns success when the user configured an external Redis server.
sub2api::uses_external_redis() {
    bashio::config.has_value 'redis_host'
}

# Loads the persisted generated secrets into the environment.
sub2api::load_secrets() {
    if [[ -f "${SUB2API_SECRETS_FILE}" ]]; then
        # shellcheck disable=SC1090
        source "${SUB2API_SECRETS_FILE}"
    fi
}
