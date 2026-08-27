## [0.1.183] - 2026-08-27

Initial release, packaging Sub2API 0.1.183.

- Runs the upstream Sub2API server binary (frontend embedded).
- Bundles PostgreSQL 18 and Valkey 8 so the add-on is self-contained.
- Optionally connects to an external PostgreSQL and/or Redis server.
- Generates and persists `JWT_SECRET` and `TOTP_ENCRYPTION_KEY` on first start,
  so restarts no longer invalidate sessions or 2FA enrolments.
- Exposes the gateway on port 8080.
