from fastapi import Depends, FastAPI, Header, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Catalog (SSO learning app)")

# In-memory store. Resets on container restart
# This is fine as the app itself is not the main concern
_catalogs: dict[int, dict] = {}
_next_id = 1


class CatalogIn(BaseModel):
    name: str


def current_user(
    x_forwarded_email: str | None = Header(default=None),
    x_forwarded_preferred_username: str | None = Header(default=None),
) -> dict:
    """In upstream proxy mode, oauth2-proxy forwards identity via X-Forwarded-*
    headers (not X-Auth-Request-*, which are for nginx auth_request mode).
    pass_user_headers defaults to true in oauth2-proxy, so these always arrive
    on authenticated requests without any extra config.
    """
    if not x_forwarded_email:
        raise HTTPException(
            status_code=500,
            detail="missing identity headers — oauth2-proxy misconfigured?",
        )
    return {"email": x_forwarded_email, "username": x_forwarded_preferred_username}


@app.get("/api/catalogs")
def list_catalogs():
    """Public: anyone can list.
    oauth2-proxy's skip_auth_routes lets GET /api/catalogs through
    without a session. No auth dependency here.
    """
    return list(_catalogs.values())


@app.post("/api/catalogs", status_code=201)
def create_catalog(body: CatalogIn, user=Depends(current_user)):
    """Protected: only authenticated users.
    Without a session, oauth2-proxy redirects the browser to Keycloak
    BEFORE the request ever reaches FastAPI. The Depends(current_user)
    is belt-and-suspenders: it reads the identity oauth2-proxy injected.
    """
    global _next_id
    item = {"id": _next_id, "name": body.name, "owner": user["email"]}
    _catalogs[_next_id] = item
    _next_id += 1
    return item


@app.put("/api/catalogs/{cid}")
def update_catalog(cid: int, body: CatalogIn, user=Depends(current_user)):
    if cid not in _catalogs:
        raise HTTPException(status_code=404, detail="not found")
    _catalogs[cid] = {**_catalogs[cid], "name": body.name}
    return _catalogs[cid]


@app.delete("/api/catalogs/{cid}", status_code=204)
def delete_catalog(cid: int, user=Depends(current_user)):
    _catalogs.pop(cid, None)


@app.get("/me")
def me(user=Depends(current_user)):
    return user
