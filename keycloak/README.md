# Keycloak click-through setup

You're doing this by hand once so you see every concept on screen.
After this you'll have: a **realm**, a **client** (the app oauth2-proxy
represents), and a **user** who can log in.

---

## 0. Prerequisite: /etc/hosts entry

The OIDC issuer URL must look identical from the browser and from
oauth2-proxy inside Docker. We use the hostname `keycloak` on both sides.

Add this line to `/etc/hosts` on your host machine:

```
127.0.0.1   keycloak
```

Verify: `ping keycloak` should resolve to `127.0.0.1`.

> **Why this matters:** Keycloak's OIDC discovery document at
> `/.well-known/openid-configuration` contains *absolute* URLs. The
> `iss` (issuer) claim in every token it signs is also absolute.
> oauth2-proxy compares the `iss` in the token against the
> `oidc_issuer_url` it was configured with. Different hostnames = token
> rejected, even if everything else works.

---

## 1. Boot the stack

```bash
docker compose up -d
docker compose logs -f keycloak   # wait until "Listening on: http://0.0.0.0:8080"
```

---

## 2. Log into the admin console

Open <http://keycloak:8080/admin>

- Username: `admin`
- Password: `admin`

(These come from `KEYCLOAK_ADMIN` / `KEYCLOAK_ADMIN_PASSWORD` in this `.env`.)

---

## 3. Create the realm

A **realm** is a tenant — an isolated set of users, clients, roles.
The `master` realm is for managing Keycloak itself; never put apps there.

- Top-left dropdown (currently "Keycloak master") → **Create realm**
- Realm name: `learn-sso`
- Save

You're now scoped to `learn-sso`. Confirm the dropdown shows it.

---

## 4. Create the client

A **client** in OAuth/OIDC vocabulary is the *application* requesting
tokens — in our case, oauth2-proxy on behalf of the FastAPI app.

- Left nav → **Clients** → **Create client**

**General settings:**
- Client type: `OpenID Connect`
- Client ID: `web-app`   ← must match `client_id` in `oauth2-proxy.cfg`
- Next

**Capability config:**
- Client authentication: **ON**   ← makes it a *confidential* client (gets a secret)
- Authorization: OFF
- Authentication flow: leave **Standard flow** checked (this is the authorization-code flow). Uncheck the rest.
- Next

**Login settings:**
- Valid redirect URIs: `http://localhost/oauth2/callback`
  - This is where Keycloak sends the user after login. Must match
    `redirect_url` in `oauth2-proxy.cfg` exactly.
- Web origins: `http://localhost`
- Save

---

## 5. Copy the client secret

- Still inside the `web-app` client → **Credentials** tab
- Copy the **Client secret** value
- Paste it into `oauth2-proxy/.env` as the value of `OAUTH2_PROXY_CLIENT_SECRET`
- Restart oauth2-proxy so it picks up the new secret:

```bash
docker compose restart oauth2-proxy
```

> **Why a secret?** Because `web-app` is *confidential* — the code exchange
> step (`code` → `tokens`) at the `/token` endpoint requires the client to
> prove it's really `web-app`. A public client (e.g. a SPA) would use PKCE
> instead.

---

## 6. Create a test user

- Left nav → **Users** → **Add user**
- Username: `alice`
- Email: `alice@example.com`
- Email verified: **ON** (oauth2-proxy may reject unverified emails by default)
- Create

Then on the user's page:
- **Credentials** tab → **Set password**
- Password: anything you'll remember
- Temporary: **OFF** (otherwise you'll be forced to reset on first login)
- Save

---

## You're done. Now verify

Back to the project root and follow the **Verification** section of the
plan at `~/.claude/plans/i-want-to-implement-distributed-reddy.md`.
TL;DR:

```bash
curl -i http://localhost/api/catalogs      # public → 200 []
open http://localhost/me                   # browser → Keycloak login → JSON with your email
```
