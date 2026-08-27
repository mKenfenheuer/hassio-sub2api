# Home Assistant Add-on: Sub2API

[Sub2API](https://github.com/Wei-Shaw/sub2api) is a self-hosted AI API gateway.
It takes subscription accounts for Claude, OpenAI, Gemini and Grok and exposes
them as unified, OpenAI-compatible API endpoints that native tools such as
Claude Code and the Codex CLI can talk to directly, with usage accounting and
shared access for multiple users.

This add-on packages the upstream server together with the PostgreSQL and Redis
services it requires, so it runs on a Home Assistant OS box without any
external infrastructure.

## Installation

1. Add this repository to your add-on store:
   `https://github.com/mKenfenheuer/hassio-sub2api`
1. Install the **Sub2API** add-on.
1. Set an `admin_password` in the **Configuration** tab. The add-on refuses to
   start without one, because it creates the initial administrator account on
   the first run.
1. Start the add-on and watch the log until it reports that the server is
   listening.
1. Click **OPEN WEB UI** and log in with `admin_email` / `admin_password`.

See [DOCS.md](DOCS.md) for the full option reference.

## A note on Ingress

This add-on deliberately does not use Home Assistant Ingress. The Sub2API
frontend is built for the site root, so it cannot be served from the dynamic
`/api/hassio_ingress/<token>/` sub-path. The add-on publishes port `8080`
instead — which is what API clients need anyway in order to reach the gateway
at a stable URL.
