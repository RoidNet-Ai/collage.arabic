#!/usr/bin/env python3
"""Read-only live audit: ASC + RevenueCat for collage.arabic.
Prints review notes verbatim, names, states, screenshots, placements,
product states + review screenshots, availability, RC offerings."""
import json, os, time, urllib.request, urllib.error
import jwt

APP = "6849205419"
now = int(time.time())
token = jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": now,
                    "exp": now + 1200, "aud": "appstoreconnect-v1"},
                   os.environ["ASC_KEY_P8"], algorithm="ES256",
                   headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})
API = "https://api.appstoreconnect.apple.com"

def call(method, path):
    req = urllib.request.Request(API + path, method=method, headers={
        "Authorization": f"Bearer {token}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=90) as resp:
            raw = resp.read().decode("utf-8", "replace")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:400]}

def all_(path):
    out, url = [], path
    while url:
        st, d = call("GET", url)
        if st >= 300:
            print("GET", url, st, json.dumps(d)[:300]); break
        out += d.get("data", [])
        nxt = (d.get("links") or {}).get("next")
        url = nxt.replace(API, "") if nxt else None
    return out

st, app = call("GET", f"/v1/apps/{APP}")
print("ASC app", st, app.get("data", {}).get("attributes"))
for info in all_(f"/v1/apps/{APP}/appInfos"):
    print("ASC appInfo", info["id"], info["attributes"])
    st, cat = call("GET", f"/v1/appInfos/{info['id']}/primaryCategory")
    print("ASC primaryCategory", (cat.get("data") or {}).get("id"))
    st, decl = call("GET", f"/v1/appInfos/{info['id']}/ageRatingDeclaration")
    print("ASC ageRating", (decl.get("data") or {}).get("attributes"))
    for loc in all_(f"/v1/appInfos/{info['id']}/appInfoLocalizations"):
        print("ASC infoLoc", loc["attributes"])
for ver in all_(f"/v1/apps/{APP}/appStoreVersions?limit=10"):
    a = ver["attributes"]
    print("ASC version", ver["id"], a)
    st, build = call("GET", f"/v1/appStoreVersions/{ver['id']}/build")
    print("ASC attached build", st, (build.get("data") or {}).get("id"),
          ((build.get("data") or {}).get("attributes") or {}))
    st, rd = call("GET", f"/v1/appStoreVersions/{ver['id']}/appStoreReviewDetail")
    rda = ((rd.get("data") or {}).get("attributes") or {})
    print("ASC reviewDetail contact", {k: rda.get(k) for k in rda if k != "notes"})
    print("ASC REVIEW NOTES VERBATIM BEGIN")
    print(rda.get("notes"))
    print("ASC REVIEW NOTES VERBATIM END")
    for loc in all_(f"/v1/appStoreVersions/{ver['id']}/appStoreVersionLocalizations"):
        la = loc["attributes"]
        print("ASC verLoc", la.get("locale"), "promo:", la.get("promotionalText"),
              "keywords:", la.get("keywords"), "support:", la.get("supportUrl"),
              "marketing:", la.get("marketingUrl"), "whatsNew:", la.get("whatsNew"))
        desc = la.get("description") or ""
        print("ASC desc", la.get("locale"), len(desc), "EULA:", "(EULA)" in desc,
              "terms:", "app-terms" in desc, "privacy:", "app-privacy" in desc)
        print("ASC desc head", desc[:160].replace("\n", " | "))
        for sset in all_(f"/v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets"):
            shots = all_(f"/v1/appScreenshotSets/{sset['id']}/appScreenshots")
            print("ASC screenshots", la.get("locale"),
                  sset["attributes"].get("screenshotDisplayType"), len(shots),
                  [((x["attributes"].get("assetDeliveryState") or {}).get("state"))
                   for x in shots])
        st, pl = call("GET", f"/v1/appStoreVersionLocalizations/{loc['id']}/appAssetLibraryPlacements")
        print("ASC placements", la.get("locale"), st,
              [(p["attributes"].get("placementType"),
                p["attributes"].get("placementState"))
               for p in pl.get("data", [])])
for b in all_(f"/v1/builds?filter[app]={APP}&limit=20&sort=-uploadedDate"):
    print("ASC build", b["id"], b["attributes"])
st, avail = call("GET", f"/v2/appAvailabilities/{APP}")
terr = all_(f"/v2/appAvailabilities/{APP}/territoryAvailabilities?limit=200")
print("ASC territoryAvailabilities", len(terr),
      "available", sum(1 for i in terr if (i.get("attributes") or {}).get("available")))
for i in terr:
    rel = ((i.get("relationships") or {}).get("territory") or {}).get("data") or {}
    if rel.get("id") in ("TUR", "USA"):
        print("ASC territory", rel.get("id"), i.get("attributes"))
inc2 = avail.get("included", [])
print("ASC availability", st, bool(avail.get("data")),
      "territories included", len(inc2),
      "available", sum(1 for i in inc2 if (i.get("attributes") or {}).get("available")))
st, avail2 = call("GET", f"/v1/apps/{APP}/appAvailabilityV2?include=territoryAvailabilities")
inc = avail2.get("included", [])
print("ASC availabilityV2", st, bool(avail2.get("data")), "included", len(inc))
for g in all_(f"/v1/apps/{APP}/subscriptionGroups"):
    print("ASC subGroup", g["id"], g["attributes"])
    for gv in all_(f"/v1/subscriptionGroups/{g['id']}/versions"):
        print("ASC subGroupVersion", gv["id"], gv["attributes"])
    for sub in all_(f"/v1/subscriptionGroups/{g['id']}/subscriptions"):
        print("ASC sub", sub["id"], sub["attributes"])
        st, shot = call("GET", f"/v1/subscriptions/{sub['id']}/appStoreReviewScreenshot")
        print("ASC sub reviewShot", st, bool(shot.get("data")))
        for sv in all_(f"/v1/subscriptions/{sub['id']}/versions"):
            print("ASC subVersion", sv["id"], sv["attributes"])
for iap in all_(f"/v1/apps/{APP}/inAppPurchasesV2?limit=50"):
    print("ASC iap", iap["id"], iap["attributes"])
    st, shot = call("GET", f"/v2/inAppPurchases/{iap['id']}/appStoreReviewScreenshot")
    print("ASC iap reviewShot", st, bool(shot.get("data")))
    for iv in all_(f"/v2/inAppPurchases/{iap['id']}/versions"):
        print("ASC iapVersion", iv["id"], iv["attributes"])
for rs in all_(f"/v1/apps/{APP}/reviewSubmissions?filter[platform]=IOS&limit=20"):
    print("ASC reviewSubmission", rs["id"], rs["attributes"])
    for it in all_(f"/v1/reviewSubmissions/{rs['id']}/items"):
        print("ASC submissionItem", it["id"], it["attributes"],
              {k: (v.get("data") or {}).get("id")
               for k, v in (it.get("relationships") or {}).items()})

# RevenueCat offerings/products (ids + store identifiers only).
key = os.environ.get("REVENUECAT_DEV_KEY", "")
if key:
    def rc(path):
        req = urllib.request.Request("https://api.revenuecat.com/v2" + path,
            headers={"Authorization": "Bearer " + key})
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                return resp.status, json.loads(resp.read().decode())
        except urllib.error.HTTPError as e:
            return e.code, {"raw": e.read().decode("utf-8", "replace")[:300]}
    pid = "proj93754e43"
    for label, path in (("apps", f"/projects/{pid}/apps?limit=100"),
                        ("products", f"/projects/{pid}/products?limit=100"),
                        ("entitlements", f"/projects/{pid}/entitlements?limit=100"),
                        ("offerings", f"/projects/{pid}/offerings?limit=100")):
        st, d = rc(path)
        items = d.get("items", [])
        print("RC", label, st, len(items))
        for it in items:
            keep = {k: it.get(k) for k in
                    ("id", "type", "store_identifier", "display_name",
                     "lookup_key", "is_current") if k in it}
            sub = it.get("play_store") or it.get("app_store") or {}
            keep.update({k: v for k, v in sub.items()
                         if isinstance(v, bool) or k in ("package_name", "bundle_id")})
            print("RC", label, keep)
        if label == "offerings":
            for off in items:
                st, d2 = rc(f"/projects/{pid}/offerings/{off['id']}/packages?limit=100")
                print("RC packages", off.get("lookup_key"), st,
                      [(p.get("lookup_key"),
                        (p.get("product") or {}).get("id")) for p in d2.get("items", [])])
print("AUDIT DONE")
