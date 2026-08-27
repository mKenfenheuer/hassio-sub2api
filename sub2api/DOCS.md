# Home Assistant Add-on: Sub2API

## Installation

1. Add this repository to your Home Assistant add-on store:
   `https://github.com/mKenfenheuer/hassio-sub2api`
1. Install the "Sub2API" add-on.
1. Configure an `admin_password` (required — see below).
1. Start the add-on and check the log.
1. Click "OPEN WEB UI" to reach the admin interface.

## Configuration

Example add-on configuration:

```yaml
log_level: info
admin_email: admin@example.com
admin_password: "a-strong-password"
run_mode: standard
jwt_expire_hours: 24
server_timing: false
env_vars:
  - name: TZ
    value: Europe/Berlin
```

**Note**: _This is just an example, don't copy and paste it! Create your own._

### Option: `admin_password` (required)

The password for the initial administrator account, which is created the first
time the add-on starts. The add-on will not start until this is set.

Changing it later has no effect on the existing account — change the password
from within the Sub2API web interface instead.

### Option: `admin_email`

The e-mail address of the initial administrator account. Like
`admin_password`, it is only used while creating that account on the first run.

### Option: `log_level`

Controls the verbosity of both the add-on and the Sub2API server. Possible
values are `trace`, `debug`, `info`, `notice`, `warning`, `error` and `fatal`.
Each level includes the messages of the more severe levels. Defaults to `info`.

### Option: `run_mode`

- `standard`: the full feature set, including billing and balance checks.
- `simple`: hides the multi-tenant/billing features and skips balance checks.
  Useful when you are the only user of the gateway.

### Option: `jwt_expire_hours`

How long a web session stays valid, in hours. Defaults to `24`.

### Option: `server_timing`

Returns `Server-Timing` headers for authenticated admin requests. Only useful
when debugging performance. Defaults to `false`.

### Option: `env_vars`

Sub2API is configured through a large number of environment variables, and this
add-on models only the most common ones as options. Anything else — gateway
tuning, OAuth client secrets, payment providers, proxy settings — can be passed
through here:

```yaml
env_vars:
  - name: UPDATE_PROXY_URL
    value: http://192.168.1.10:3128
  - name: GEMINI_OAUTH_CLIENT_ID
    value: "..."
```

The full list of supported variables is documented in the
[upstream repository](https://github.com/Wei-Shaw/sub2api/blob/main/deploy/.env.example).

Variables set here take precedence over nothing else: they are applied last, so
they can also override values the add-on derives from the options above. Be
careful not to override `DATABASE_*` or `REDIS_*` this way — use the dedicated
options below instead.

## Databases

By default the add-on runs its own PostgreSQL 18 and Valkey (Redis) servers
inside the add-on container. Both bind to `127.0.0.1` only and are not reachable
from your network. Their data lives in the add-on's `/data` volume and is
therefore included in Home Assistant backups.

### Using an external PostgreSQL server

Set `database_host` to switch to an external server; the bundled one is then
not started at all.

```yaml
database_host: 192.168.1.20
database_port: 5432
database_username: sub2api
database_password: "..."
database_name: sub2api
database_sslmode: disable
```

The database must already exist and the user must own it. Sub2API runs its own
schema migrations on start.

### Using an external Redis server

Set `redis_host` to switch to an external server; the bundled Valkey is then not
started at all.

```yaml
redis_host: 192.168.1.21
redis_port: 6379
redis_username: ""
redis_password: "..."
redis_db: 0
redis_tls: false
```

The two options are independent — you can use an external PostgreSQL with the
bundled Valkey, or the other way around.

## Secrets

On first start the add-on generates a `JWT_SECRET` and a `TOTP_ENCRYPTION_KEY`
and stores them in `/data/secrets.env`. This matters: Sub2API generates random
ones when they are unset, which would log every user out and permanently
invalidate every 2FA enrolment on each restart. Persisting them keeps sessions
and authenticator apps working across restarts and updates.

The same file holds the generated password for the bundled PostgreSQL role.

## Network

The add-on publishes port `8080`, which serves both the admin web interface and
the API gateway itself. Point your API clients at
`http://<home-assistant-host>:8080`.

Sub2API is an authenticated gateway to your paid AI subscriptions. Do not
forward this port to the internet without putting a TLS-terminating reverse
proxy in front of it.

## Upgrading PostgreSQL

The bundled PostgreSQL major version is pinned to 18. If a future release of the
add-on moves to a newer major version, the existing data directory cannot be
started by the new server. The add-on detects this and refuses to start with an
explanatory message rather than silently creating an empty cluster — so a failed
start after an update is a warning, not data loss.

## Support

For problems with the add-on packaging, open an issue on
[this repository](https://github.com/mKenfenheuer/hassio-sub2api/issues).

For problems with Sub2API itself, refer to the
[upstream repository](https://github.com/Wei-Shaw/sub2api).
