#!/usr/bin/env python3
"""Play production publish for collage.arabic.

Modes: inspect | draft | submit
- inspect: read-only listings/images/tracks/products.
- draft: upload AAB (if AAB_PATH), production release draft + notes,
  validate, commit with changesNotSentForReview=true.
- submit: same but commit changesNotSentForReview=false explicitly.
Images are uploaded only when IMAGES_READY=1 (Omar's approved set in
fastlane/metadata/android/<lang>/images); otherwise existing live
images are reported and never replaced with the old rejected set.
"""
import json, os, sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession

PKG = "com.roidnet.collage.arabic"
MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
CODE = os.environ.get("VERSION_CODE", "4")
NAME = os.environ.get("VERSION_NAME", "1.1.0")
info = json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"])
creds = service_account.Credentials.from_service_account_info(
    info, scopes=["https://www.googleapis.com/auth/androidpublisher"])
s = AuthorizedSession(creds)
B = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
FAIL = []

def call(method, url, **kw):
    r = s.request(method, url, **kw)
    try:
        body = r.json()
    except Exception:
        body = {"raw": r.text[:500]}
    print(method, url.split("/applications/")[-1][:100], "->", r.status_code,
          "" if r.ok else json.dumps(body)[:500])
    if not r.ok:
        FAIL.append(f"{method} {url} {r.status_code}")
    return r, body

def read(p):
    return open(p, encoding="utf-8").read().strip()

def images_report(eid):
    out = {}
    for lang in ("en-US", "ar"):
        out[lang] = {}
        for typ in ("icon", "featureGraphic", "phoneScreenshots"):
            r, d = call("GET", f"{B}/edits/{eid}/listings/{lang}/{typ}")
            imgs = d.get("images", []) if isinstance(d, dict) else []
            out[lang][typ] = len(imgs)
            print("PLAY images", lang, typ, len(imgs),
                  [i.get("url", "")[:60] for i in imgs[:2]])
    return out

def upload_images(eid):
    for lang, folder in (("en-US", "en-US"), ("ar", "ar")):
        base = f"fastlane/metadata/android/{folder}/images"
        plan = [("icon", [f"{base}/icon.png"]),
                ("featureGraphic", [f"{base}/featureGraphic.png"]),
                ("phoneScreenshots",
                 [f"{base}/phoneScreenshots/0{i}.png" for i in range(1, 9)])]
        for typ, files in plan:
            call("DELETE", f"{B}/edits/{eid}/listings/{lang}/{typ}")
            for f in files:
                if not os.path.exists(f):
                    print("MISSING image file", f); FAIL.append(f); continue
                with open(f, "rb") as fh:
                    data = fh.read()
                r = s.post(
                    "https://androidpublisher.googleapis.com/upload/"
                    f"androidpublisher/v3/applications/{PKG}/edits/{eid}"
                    f"/listings/{lang}/{typ}?uploadType=media",
                    data=data, headers={"Content-Type": "image/png"})
                print("PLAY upload image", lang, typ, f, "->", r.status_code,
                      "" if r.ok else r.text[:300])
                if not r.ok:
                    FAIL.append(f"image {lang} {typ} {f}")

def products_report():
    for pid in ("com.roidnet.collage.arabic.pro_weekly",
                "com.roidnet.collage.arabic.pro_monthly",
                "com.roidnet.collage.arabic.pro_yearly",
                "pro_yearly_discount"):
        r, d = call("GET", f"{B}/subscriptions/{pid}")
        print("PLAY sub", pid,
              [(b.get("basePlanId"), b.get("state"))
               for b in d.get("basePlans", [])])
    for pid in ("com.roidnet.collage.arabic.pro_lifetime",
                "com.roidnet.collage.arabic.pro_lifetime_discount"):
        r, d = call("GET", f"{B}/oneTimeProducts/{pid}")
        print("PLAY one-time", pid,
              [(o.get("purchaseOptionId"), o.get("state"))
               for o in d.get("purchaseOptions", [])])

def tracks_report(eid):
    r, d = call("GET", f"{B}/edits/{eid}/tracks")
    for tr in d.get("tracks", []):
        print("PLAY track", tr.get("track"),
              [(x.get("status"), x.get("versionCodes"), x.get("name"),
                [(n.get("language"), len(n.get("text", "")))
                 for n in x.get("releaseNotes", [])])
               for x in tr.get("releases", [])])

r, edit = call("POST", f"{B}/edits", json={})
eid = edit["id"]
if MODE == "inspect":
    for lang in ("en-US", "ar"):
        r, d = call("GET", f"{B}/edits/{eid}/listings/{lang}")
        print("PLAY listing", lang, d.get("title"), "|",
              (d.get("shortDescription") or "")[:80])
    images_report(eid)
    tracks_report(eid)
    r, d = call("GET", f"{B}/edits/{eid}/bundles")
    print("PLAY bundles", [b.get("versionCode") for b in d.get("bundles", [])])
    call("DELETE", f"{B}/edits/{eid}")
    products_report()
    print("FAILURES", FAIL)
    sys.exit(1 if FAIL else 0)

# draft / submit
for lang, folder in (("en-US", "en-US"), ("ar", "ar")):
    m = f"fastlane/metadata/android/{folder}"
    call("PUT", f"{B}/edits/{eid}/listings/{lang}", json={
        "language": lang, "title": read(f"{m}/title.txt")[:30],
        "shortDescription": read(f"{m}/short_description.txt")[:80],
        "fullDescription": read(f"{m}/full_description.txt")[:4000]})
call("PUT", f"{B}/edits/{eid}/details", json={
    "defaultLanguage": "en-US", "contactEmail": "info@roidnet.com",
    "contactWebsite": "https://roidnet.com",
    "contactPhone": "+905510185488"})
if os.environ.get("IMAGES_READY") == "1":
    upload_images(eid)
else:
    print("IMAGES not approved yet: live images left untouched")
    images_report(eid)
aab = os.environ.get("AAB_PATH", "")
if aab and os.path.exists(aab):
    with open(aab, "rb") as fh:
        data = fh.read()
    r = s.post("https://androidpublisher.googleapis.com/upload/"
               f"androidpublisher/v3/applications/{PKG}/edits/{eid}"
               "/bundles?uploadType=media", data=data,
               headers={"Content-Type": "application/octet-stream"})
    print("PLAY upload AAB ->", r.status_code, "" if r.ok else r.text[:400])
    if r.ok:
        print("PLAY AAB versionCode", r.json().get("versionCode"))
    elif "already" not in r.text.lower() and "version code" not in r.text.lower():
        FAIL.append("aab upload")
notes = [{"language": lang,
          "text": read(f"fastlane/metadata/android/{folder}/changelogs/default.txt")[:500]}
         for lang, folder in (("en-US", "en-US"), ("ar", "ar"))]
for n in notes:
    print("PLAY notes", n["language"], len(n["text"]), "chars")
call("PUT", f"{B}/edits/{eid}/tracks/production", json={
    "track": "production",
    "releases": [{"name": NAME, "status": "draft",
                  "versionCodes": [str(CODE)], "releaseNotes": notes}]})
call("POST", f"{B}/edits/{eid}:validate", json={})
if MODE == "draft":
    # First-release app: Play rejects changesNotSentForReview ("Changes
    # are sent for review automatically", run 50346928380), so a plain
    # commit would send incomplete changes. Validate-only draft: delete
    # the edit, send nothing.
    call("DELETE", f"{B}/edits/{eid}")
    print("PLAY draft validated, edit deleted, nothing sent for review")
else:
    r, d = call("POST", f"{B}/edits/{eid}:commit",
                params={"changesNotSentForReview": "false"})
    print("PLAY commit submit changesNotSentForReview=false", r.status_code)
    if r.status_code == 400 and "must not be set" in json.dumps(d):
        FAIL.remove(f"POST {B}/edits/{eid}:commit 400")
        r, d = call("POST", f"{B}/edits/{eid}:commit", json={})
        print("PLAY commit plain (auto-send app)", r.status_code)

# Independent read-back in a fresh edit.
r, edit = call("POST", f"{B}/edits", json={})
eid = edit["id"]
tracks_report(eid)
images_report(eid)
for lang in ("en-US", "ar"):
    r, d = call("GET", f"{B}/edits/{eid}/listings/{lang}")
    print("PLAY readback listing", lang, d.get("title"))
call("DELETE", f"{B}/edits/{eid}")
products_report()
print("FAILURES", FAIL)
sys.exit(1 if FAIL else 0)
