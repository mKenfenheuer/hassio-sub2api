## [0.2.32.1] - 2026-12-25

- Fix every login being rejected with "Too many requests" (HTTP 429). The
  bundled Valkey 9 ships its Lua engine as a separate module, which was not
  installed, so Sub2API's rate limiter could not run its scripts and failed
  closed. The add-on now installs `valkey-lua` and loads the module.

## [0.2.32] - 2026-12-25

Update to Sub2API 0.2.32 and base image 22.0.0.

- Sub2API 0.2.x brings Claude Opus 5.6 / Sonnet 5.6 model support, Kimi /
  GLM / MiniMax catalog and pricing updates, and many gateway fixes. See the
  [upstream release notes](https://github.com/Wei-Shaw/sub2api/releases) for
  details.
- Base image moves from Alpine 3.21 to 3.25; PostgreSQL 18 and Valkey are
  still installed via apk.

## [0.1.183] - 2026-08-27

Initial release, packaging Sub2API 0.1.183.

- Runs the upstream Sub2API server binary (frontend embedded).
- Bundles PostgreSQL 18 and Valkey 8 so the add-on is self-contained.
- Optionally connects to an external PostgreSQL and/or Redis server.
- Generates and persists `JWT_SECRET` and `TOTP_ENCRYPTION_KEY` on first start,
  so restarts no longer invalidate sessions or 2FA enrolments.
- Exposes the gateway on port 8080.
