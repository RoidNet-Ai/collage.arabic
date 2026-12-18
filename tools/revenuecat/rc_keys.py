#!/usr/bin/env python3
"""Fetch RevenueCat public SDK keys + push store credentials, via API v2.

Uses org secret REVENUECAT_DEV_KEY (never printed). Public keys come from
GET /v2/projects/{id}/apps/{app_id}/public_api_keys, are masked in logs,
and are written to $GITHUB_ENV for the build step only. Store credentials
(Play service account, ASC + subscription keys, vendor number) are pushed
from org secrets and verified by re-reading the app flags.
"""
import json, os, sys, urllib.error, urllib.request

API = "https://api.revenuecat.com/v2"
PKG = "com.roidnet.collage.arabic"
FAIL = []

def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API + path, data=data, method=method, headers={
        "Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"],
        "Content-Type": "application/json", "Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode("utf-8", "replace")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:300]}

def items(path):
    status, data = call("GET", path + ("&" if "?" in path else "?") + "limit=100")
    if status >= 300:
        print("GET", path, "->", status, json.dumps(data)[:300]); FAIL.append(path)
        return []
    return data.get("items", [])

projects = items("/projects")
# Project name uses a one-dot leader (collage\u2024arabic); match by the
# known project id first, then by normalized name.
project = next((p for p in projects if p.get("id") == "proj93754e43"), None)
if not project:
    project = next(
        (p for p in projects
         if p.get("name", "").replace("\u2024", ".").lower() == "collage.arabic"),
        None)
if not project:
    print("PROJECT not found among", [p.get("name") for p in projects]); sys.exit(1)
PID = project["id"]
print("PROJECT", PID)

apps = items(f"/projects/{PID}/apps")
play = next((a for a in apps if a.get("type") == "play_store"), None)
ios = next((a for a in apps if a.get("type") == "app_store"), None)
print("APPS play=", play and play.get("id"), "ios=", ios and ios.get("id"))
if not play or not ios:
    sys.exit(1)

def flags(app, label):
    sub = app.get("play_store") or app.get("app_store") or {}
    keep = {k: v for k, v in sub.items()
            if isinstance(v, bool) or k in ("package_name", "bundle_id")}
    print(label, "flags", json.dumps(keep))
    return keep

flags(play, "play before")
flags(ios, "ios before")

# Push store credentials from org secrets (values never printed).
play_json = os.environ.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") or os.environ.get("FIREBASE_SA_JSON")
if play_json:
    status, data = call("POST", f"/projects/{PID}/apps/{play['id']}",
                        {"play_store": {"package_name": PKG,
                                        "play_service_account_credentials_json": play_json}})
    print("push play credentials ->", status)
    if status >= 300:
        print(json.dumps(data)[:300]); FAIL.append("play credentials")
if os.environ.get("ASC_KEY_P8"):
    status, data = call("POST", f"/projects/{PID}/apps/{ios['id']}",
                        {"app_store": {
                            "bundle_id": PKG,
                            "app_store_connect_api_key": os.environ["ASC_KEY_P8"],
                            "app_store_connect_api_key_id": os.environ.get("ASC_KEY_ID", "XNCL6YSP92"),
                            "app_store_connect_api_key_issuer": os.environ.get("ASC_ISSUER_ID", "b2ce6a35-e81a-49bf-8d70-71266b8ae739"),
                            "subscription_private_key": os.environ.get("ASC_SUBSCRIPTION_KEY_P8", ""),
                            "subscription_key_id": os.environ.get("ASC_SUBSCRIPTION_KEY_ID", ""),
                            "subscription_key_issuer": os.environ.get("ASC_SUBSCRIPTION_ISSUER_ID", ""),
                            "app_store_connect_vendor_number": "91129713"}})
    print("push asc credentials ->", status)
    if status >= 300:
        print(json.dumps(data)[:300]); FAIL.append("asc credentials")

# Re-read flags after push.
apps = items(f"/projects/{PID}/apps")
play = next(a for a in apps if a.get("type") == "play_store")
ios = next(a for a in apps if a.get("type") == "app_store")
flags(play, "play after")
flags(ios, "ios after")

# Products / entitlement / offerings summary.
products = items(f"/projects/{PID}/products")
print("PRODUCTS", len(products),
      sorted({p.get("store_identifier", "") for p in products}))
ents = items(f"/projects/{PID}/entitlements")
print("ENTITLEMENTS", [(e.get("id"), e.get("lookup_key")) for e in ents])
offerings = items(f"/projects/{PID}/offerings")
print("OFFERINGS", [(o.get("lookup_key"), o.get("is_current")) for o in offerings])

# Public SDK keys.
def public_key(app, prefix, env_name):
    status, data = call("GET", f"/projects/{PID}/apps/{app['id']}/public_api_keys")
    print(env_name, "endpoint ->", status)
    keys = []
    if isinstance(data, dict):
        for item in data.get("items", []) or []:
            if isinstance(item, dict):
                for v in item.values():
                    if isinstance(v, str) and v.startswith(prefix):
                        keys.append(v)
        for v in data.values():
            if isinstance(v, str) and v.startswith(prefix):
                keys.append(v)
    if not keys:
        print(env_name, "NO KEY in response shape", list(data.keys()) if isinstance(data, dict) else type(data))
        FAIL.append(env_name)
        return
    key = keys[0]
    print(f"::add-mask::{key}")
    print(env_name, "present prefix", prefix, "length", len(key))
    # Prove the public key resolves real offerings (packages/products).
    try:
        req = urllib.request.Request(
            "https://api.revenuecat.com/v1/subscribers/"
            "%24RCAnonymousID%3Aci-proof/offerings",
            headers={"Authorization": "Bearer " + key,
                     "X-Platform": "android" if prefix == "goog_" else "ios"})
        with urllib.request.urlopen(req, timeout=60) as resp:
            off = json.loads(resp.read())
        summary = [(o.get("identifier"),
                    [(pk.get("identifier"),
                      pk.get("platform_product_identifier"))
                     for pk in o.get("packages", [])])
                   for o in off.get("offerings", [])]
        print(env_name, "offerings via public key:", summary)
    except Exception as e:
        print(env_name, "offerings check failed", type(e).__name__, str(e)[:200])
    env_file = os.environ.get("GITHUB_ENV")
    if env_file:
        with open(env_file, "a") as fh:
            fh.write(f"{env_name}={key}\n")

public_key(play, "goog_", "RC_ANDROID_KEY")
public_key(ios, "appl_", "RC_IOS_KEY")

print("FAILURES", FAIL)
sys.exit(1 if FAIL else 0)
