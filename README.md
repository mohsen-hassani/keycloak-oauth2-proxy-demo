# SSO Auth — Keycloak + oauth2-proxy + nginx demo

> **The point of this repo is the IdP and proxy wiring, not the app.**
> The FastAPI service is intentionally trivial — a thin target that lets you
> observe authentication and identity propagation end-to-end.

---

## What this demonstrates

| Concept | Component |
|---|---|
| Identity Provider (IdP) | Keycloak 26 (OIDC) |
| Authentication middleware | oauth2-proxy v7.6.0 (upstream proxy mode) |
| TLS termination + routing | nginx (Let's Encrypt certs mounted from host) |
| Identity propagation | `X-Forwarded-Email` / `X-Forwarded-Preferred-Username` headers |
| Public vs protected routes | `skip_auth_routes` in oauth2-proxy config |
| Confidential OIDC client | Authorization Code flow with client secret |

---

## Architecture

```
Browser
  │
  ▼
nginx  (TLS termination, HTTP redirect → HTTPS)
  │
  ├── sso-app.mohsen-hassani.com ──► oauth2-proxy  ──── OIDC ────► Keycloak ◄── PostgreSQL
  │                                       │                          (IdP)
  │                                       ▼
  │                                   FastAPI app
  │
  └── sso-idp.mohsen-hassani.com ──► Keycloak (admin console)
```

Unauthenticated requests to protected routes never reach FastAPI — oauth2-proxy
redirects the browser to Keycloak before forwarding. Once authenticated,
oauth2-proxy injects the user's identity as request headers and proxies through.

---

## Repository layout

```
├── app/                  Minimal FastAPI catalog service (the demo target)
├── keycloak/             Keycloak click-through setup guide (README.md)
├── oauth2-proxy/         oauth2-proxy config and secrets
├── nginx/                nginx config (TLS termination, reverse proxy)
├── infra/                Terraform — provisions the production server
├── .github/workflows/    CI/CD — builds the app image and deploys
├── docker-compose.yml    Full stack definition
└── deploy.sh             Manual deploy helper (rsync + docker compose up)
```

---

## Quick start (local)

### Prerequisites

- Docker with Compose v2
- An entry in `/etc/hosts` so the OIDC issuer URL resolves the same way from
  the browser and from inside Docker:

```
127.0.0.1   keycloak
```

### 1. Boot the stack

```bash
docker compose up -d
docker compose logs -f keycloak   # wait for "Listening on: http://0.0.0.0:8080"
```

### 2. Configure Keycloak

Follow the step-by-step guide in [`keycloak/README.md`](keycloak/README.md).
It walks through creating a realm (`learn-sso`), a confidential client
(`web-app`), and a test user.

### 3. Verify

```bash
# Public route — no session required
curl -i http://localhost/api/catalogs        # → 200 []

# Protected route — browser redirects to Keycloak login
open http://localhost/me                     # → JSON with email after login
```

---

## Production deployment

Infrastructure is provisioned with Terraform (`infra/`). TLS certificates are
managed with Let's Encrypt (Certbot) on the host and mounted into the nginx
container. The CI pipeline builds and pushes the app image; `deploy.sh` rsyncs
the compose project to the server and restarts services.

Domains:
- `sso-idp.mohsen-hassani.com` — Keycloak admin console
- `sso-app.mohsen-hassani.com` — the protected FastAPI app

---

## Key configuration touchpoints

| File | What to look at |
|---|---|
| `oauth2-proxy/oauth2-proxy.cfg` | `skip_auth_routes`, `upstreams`, `oidc_issuer_url`, header passthrough |
| `keycloak/.env` | `KC_HOSTNAME`, `KC_DB_*` |
| `oauth2-proxy/.env` | `OAUTH2_PROXY_CLIENT_SECRET`, `OAUTH2_PROXY_COOKIE_SECRET` |
| `nginx/nginx.conf` | Virtual hosts, TLS cert paths, proxy headers |
| `docker-compose.yml` | Service wiring, cert volume mount |
