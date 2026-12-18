#!/usr/bin/env python3
"""Link collage.arabic fully on Google Play + App Store Connect via API.

Idempotent, no review submission, no production release. Play: listings
EN/AR, contact, subscriptions + one-time products ACTIVE at the study
prices, internal-track draft with the new AAB + release notes.
ASC: app 6849205419 rename (no "arabic" in title), category, age rating,
copyright, MANUAL release, 175-territory availability, localizations
EN/AR with Terms/Privacy, review notes, subscription group + 4 subs +
2 lifetime IAPs at matching prices, territories.
Prints ids/statuses only, never secrets."""
import json, os, sys, time, urllib.request, urllib.error

PKG = "com.roidnet.collage.arabic"
APP_ID = "6849205419"
PRICES = {"pro_weekly": "1.99", "pro_monthly": "3.99",
          "pro_yearly": "19.99", "pro_lifetime": "39.99",
          "pro_yearly_discount": "14.99", "pro_lifetime_discount": "29.99"}
PERIODS = {"pro_weekly": ("P1W", "ONE_WEEK"),
           "pro_monthly": ("P1M", "ONE_MONTH"),
           "pro_yearly": ("P1Y", "ONE_YEAR"),
           "pro_yearly_discount": ("P1Y", "ONE_YEAR")}
NAMES = {
    "pro_weekly": ("Pro Weekly", "برو أسبوعي"),
    "pro_monthly": ("Pro Monthly", "برو شهري"),
    "pro_yearly": ("Pro Yearly", "برو سنوي"),
    "pro_lifetime": ("Pro Lifetime", "برو مدى الحياة"),
    "pro_yearly_discount": ("Pro Yearly Offer", "عرض برو السنوي"),
    "pro_lifetime_discount": ("Pro Lifetime Offer", "عرض برو مدى الحياة"),
}
DESC = ("All Pro frames, fonts and colours. No ads.",
        "كل قوالب برو والخطوط والألوان، بلا إعلانات.")
FAIL = []


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read().strip()


def money(usd):
    units, _, frac = usd.partition(".")
    return {"currencyCode": "USD", "units": units,
            "nanos": int((frac + "000000000")[:9])}


# ---------------------------------------------------------------- Play
def play():
    from google.oauth2 import service_account
    from google.auth.transport.requests import AuthorizedSession
    info = json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"])
    creds = service_account.Credentials.from_service_account_info(
        info, scopes=["https://www.googleapis.com/auth/androidpublisher"])
    s = AuthorizedSession(creds)
    base = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"

    def call(method, url, **kw):
        r = s.request(method, url, **kw)
        body = {}
        try:
            body = r.json()
        except Exception:
            body = {"raw": r.text[:300]}
        print("PLAY", method, url.split("/applications/")[-1][:90], "->",
              r.status_code, "" if r.ok else json.dumps(body)[:300])
        if not r.ok:
            FAIL.append(f"play {method} {url} {r.status_code}")
        return r, body

    # Listings + details in one edit, committed (metadata only).
    r, edit = call("POST", f"{base}/edits", json={})
    eid = edit["id"]
    for lang, folder in (("en-US", "en-US"), ("ar", "ar")):
        m = f"fastlane/metadata/android/{folder}"
        call("PUT", f"{base}/edits/{eid}/listings/{lang}", json={
            "language": lang,
            "title": read(f"{m}/title.txt")[:30],
            "shortDescription": read(f"{m}/short_description.txt")[:80],
            "fullDescription": read(f"{m}/full_description.txt")[:4000]})
    call("PUT", f"{base}/edits/{eid}/details", json={
        "defaultLanguage": "en-US",
        "contactEmail": "info@roidnet.com",
        "contactWebsite": "https://roidnet.com"})
    # Internal draft release with the new AAB + notes, if provided.
    aab = os.environ.get("AAB_PATH", "")
    if aab and os.path.exists(aab):
        with open(aab, "rb") as f:
            data = f.read()
        r = s.post(f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3"
                   f"/applications/{PKG}/edits/{eid}/bundles?uploadType=media",
                   data=data, headers={"Content-Type": "application/octet-stream"})
        print("PLAY upload AAB ->", r.status_code,
              "" if r.ok else r.text[:300])
        if r.ok:
            code = str(r.json()["versionCode"])
            notes = [{"language": lang,
                      "text": read(f"fastlane/metadata/android/{folder}/changelogs/default.txt")[:500]}
                     for lang, folder in (("en-US", "en-US"), ("ar", "ar"))]
            call("PUT", f"{base}/edits/{eid}/tracks/internal", json={
                "track": "internal",
                "releases": [{"name": "1.1.0", "status": "draft",
                              "versionCodes": [code],
                              "releaseNotes": notes}]})
        else:
            FAIL.append("play aab upload")
    call("POST", f"{base}/edits/{eid}:commit", json={})

    # Subscriptions (weekly/monthly/yearly + yearly discount).
    for suf, (period, _) in PERIODS.items():
        # Play subscription ids cap at 40 chars; the discount id is plain
        # (matches the RevenueCat store identifier).
        pid = suf if suf == "pro_yearly_discount" else f"{PKG}.{suf}"
        plan = suf[4:] if suf != "pro_yearly_discount" else "yearly-discount"
        r, cur = call("GET", f"{base}/subscriptions/{pid}")
        listings = [{"languageCode": "en-US", "title": NAMES[suf][0],
                     "description": DESC[0],
                     "benefits": ["All Pro frames and fonts. No ads."]},
                    {"languageCode": "ar", "title": NAMES[suf][1],
                     "description": DESC[1],
                     "benefits": ["كل قوالب برو، بلا إعلانات"]}]
        base_plan = {
            "basePlanId": plan, "state": "ACTIVE",
            "autoRenewingBasePlanType": {"billingPeriodDuration": period,
                                     "gracePeriodDuration": "P3D",
                                     "accountHoldDuration": "P30D",
                                     "resubscribeState": "RESUBSCRIBE_STATE_ACTIVE"},
            "regionalConfigs": [{"regionCode": "US",
                                 "newSubscriberAvailability": True,
                                 "price": money(PRICES[suf])}],
            "otherRegionsConfig": {"usdPrice": money(PRICES[suf]),
                                   "eurPrice": {**money(PRICES[suf]),
                                                "currencyCode": "EUR"},
                                   "newSubscriberAvailability": True}}
        body = {"packageName": PKG, "productId": pid,
                "listings": listings, "basePlans": [base_plan]}
        if r.status_code == 404:
            call("POST", f"{base}/subscriptions?productId={pid}"
                         "&regionsVersion.version=2026/01", json=body)
        else:
            call("PATCH", f"{base}/subscriptions/{pid}"
                          "?updateMask=listings,basePlans"
                          "&regionsVersion.version=2026/01", json=body)
        call("POST", f"{base}/subscriptions/{pid}/basePlans/{plan}:activate",
             json={})

    # One-time products (lifetime + discount).
    for suf in ("pro_lifetime", "pro_lifetime_discount"):
        pid = f"{PKG}.{suf}"
        r, cur = call("GET", f"{base}/oneTimeProducts/{pid}")
        body = {"packageName": PKG, "productId": pid,
                "listings": [
                    {"languageCode": "en-US", "title": NAMES[suf][0],
                     "description": DESC[0]},
                    {"languageCode": "ar", "title": NAMES[suf][1],
                     "description": DESC[1]}],
                "purchaseOptions": [{
                    "purchaseOptionId": "buy", "state": "ACTIVE",
                    "buyOption": {"legacyCompatible": True,
                                  "multiQuantityEnabled": False},
                    "regionalPricingAndAvailabilityConfigs": [{
                        "regionCode": "US", "price": money(PRICES[suf]),
                        "availability": "AVAILABLE"}],
                    "newRegionsConfig": {"usdPrice": money(PRICES[suf]),
                                         "eurPrice": {**money(PRICES[suf]),
                                                      "currencyCode": "EUR"},
                                         "availability": "AVAILABLE"}}]}
        call("POST", f"{base}/oneTimeProducts:batchUpdate", json={
            "requests": [{"oneTimeProduct": body,
                          "updateMask": "listings,purchaseOptions",
                          "regionsVersion": {"version": "2026/01"},
                          "allowMissing": True,
                          "latencyTolerance":
                              "PRODUCT_UPDATE_LATENCY_TOLERANCE_LATENCY_TOLERANT"}]})
        call("POST", f"{base}/oneTimeProducts/{pid}/purchaseOptions:batchUpdateStates",
             json={"requests": [{"activatePurchaseOptionRequest": {
                 "packageName": PKG, "productId": pid,
                 "purchaseOptionId": "buy"}}]})

    # Read-back.
    r, edit = call("POST", f"{base}/edits", json={})
    eid = edit["id"]
    for lang in ("en-US", "ar"):
        r, d = call("GET", f"{base}/edits/{eid}/listings/{lang}")
        print("PLAY listing", lang, d.get("title"))
    r, d = call("GET", f"{base}/edits/{eid}/tracks/internal")
    print("PLAY internal track", json.dumps(d)[:400])
    call("DELETE", f"{base}/edits/{eid}")
    for suf in PERIODS:
        pid = suf if suf == "pro_yearly_discount" else f"{PKG}.{suf}"
        r, d = call("GET", f"{base}/subscriptions/{pid}")
        plans = [(b.get("basePlanId"), b.get("state"))
                 for b in d.get("basePlans", [])]
        print("PLAY sub", suf, plans)
    for suf in ("pro_lifetime", "pro_lifetime_discount"):
        r, d = call("GET", f"{base}/oneTimeProducts/{PKG}.{suf}")
        opts = [(o.get("purchaseOptionId"), o.get("state"))
                for o in d.get("purchaseOptions", [])]
        print("PLAY one-time", suf, opts)


# ----------------------------------------------------------------- ASC
def asc():
    import jwt
    now = int(time.time())
    token = jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1200,
         "aud": "appstoreconnect-v1"},
        os.environ["ASC_KEY_P8"], algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})
    api = "https://api.appstoreconnect.apple.com"

    def call(method, path, body=None, quiet=False):
        data = json.dumps(body).encode() if body is not None else None
        req = urllib.request.Request(api + path, data=data, method=method,
                                     headers={"Authorization": f"Bearer {token}",
                                              "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=90) as resp:
                raw = resp.read().decode("utf-8", "replace")
                out = json.loads(raw) if raw else {}
                if not quiet:
                    print("ASC", method, path[:100], "->", resp.status)
                return resp.status, out
        except urllib.error.HTTPError as e:
            raw = e.read().decode("utf-8", "replace")
            try:
                out = json.loads(raw)
            except Exception:
                out = {"raw": raw[:400]}
            print("ASC", method, path[:100], "->", e.code,
                  json.dumps(out)[:400])
            if e.code >= 400 and method != "GET":
                FAIL.append(f"asc {method} {path} {e.code}")
            return e.code, out

    _, app = call("GET", f"/v1/apps/{APP_ID}")
    print("ASC app", APP_ID, app.get("data", {}).get("attributes"))
    _, infos = call("GET", f"/v1/apps/{APP_ID}/appInfos")
    info = infos["data"][0]
    info_id = info["id"]
    print("ASC appInfo", info_id, info["attributes"].get("appStoreState"),
          info["attributes"].get("primaryLocale"))
    # Category Photo & Video; content rights own content.
    call("PATCH", f"/v1/appInfos/{info_id}", {"data": {
        "type": "appInfos", "id": info_id,
        "relationships": {
            "primaryCategory": {"data": {"type": "appCategories",
                                         "id": "PHOTO_AND_VIDEO"}}}}})

    # Age rating: everything none/false (photo editor, ads, no UGC sharing
    # beyond user's own export, no gambling/contests).
    _, decl = call("GET", f"/v1/appInfos/{info_id}/ageRatingDeclaration")
    decl_id = decl["data"]["id"]
    attrs = {k: "NONE" for k in (
        "alcoholTobaccoOrDrugUseOrReferences", "contests",
        "gamblingSimulated", "gunsOrOtherWeapons",
        "horrorOrFearThemes", "matureOrSuggestiveThemes",
        "medicalOrTreatmentInformation", "profanityOrCrudeHumor",
        "sexualContentGraphicAndNudity", "sexualContentOrNudity",
        "violenceCartoonOrFantasy", "violenceRealistic",
        "violenceRealisticProlongedGraphicOrSadistic")}
    attrs.update({"advertising": True})
    attrs.update({k: False for k in (
        "gambling", "lootBox", "parentalControls",
        "ageAssurance", "healthOrWellnessTopics", "messagingAndChat",
        "userGeneratedContent", "unrestrictedWebAccess", "sharedLocation",
        "socialMedia", "socialMediaAgeRestricted",
        "datingAndRelationships")})
    call("PATCH", f"/v1/ageRatingDeclarations/{decl_id}", {"data": {
        "type": "ageRatingDeclarations", "id": decl_id,
        "attributes": attrs}})

    # Version 1.1.0, MANUAL, copyright.
    _, vers = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions?limit=10")
    ver = next((v for v in vers["data"]
                if v["attributes"].get("versionString") == "1.1.0"), None)
    if not ver and vers["data"]:
        ver = vers["data"][0]  # patch the PREPARE version in place
    if not ver:
        _, created = call("POST", "/v1/appStoreVersions", {"data": {
            "type": "appStoreVersions",
            "attributes": {"platform": "IOS", "versionString": "1.1.0",
                           "releaseType": "MANUAL",
                           "copyright": "2026 RoidNet"},
            "relationships": {"app": {"data": {"type": "apps",
                                               "id": APP_ID}}}}})
        ver = created.get("data", {})
    ver_id = ver.get("id")
    print("ASC version", ver_id, ver.get("attributes"))
    if ver_id:
        call("PATCH", f"/v1/appStoreVersions/{ver_id}", {"data": {
            "type": "appStoreVersions", "id": ver_id,
            "attributes": {"versionString": "1.1.0",
                           "releaseType": "MANUAL",
                           "copyright": "2026 RoidNet"}}})

    # Localizations (appInfo: name/subtitle/privacy; version: rest).
    locs = {"en-US": "en-US", "ar-SA": "ar-SA"}
    _, existing = call("GET", f"/v1/appInfos/{info_id}/appInfoLocalizations")
    by_locale = {l["attributes"]["locale"]: l for l in existing["data"]}
    for locale, folder in locs.items():
        m = f"fastlane/metadata/ios/{folder}"
        attrs = {"name": read(f"{m}/name.txt"),
                 "subtitle": read(f"{m}/subtitle.txt")[:30],
                 "privacyPolicyUrl": "https://roidnet.com/links/app-privacy.html"}
        if locale in by_locale:
            lid = by_locale[locale]["id"]
            names = [attrs["name"]]
            if locale == "en-US":
                names += ["Collage Studio - Photo Grid Maker",
                          "Photo Collage Studio Grid",
                          "Collage Studio Photo Maker"]
            for candidate in names:
                attrs["name"] = candidate
                status, _ = call("PATCH", f"/v1/appInfoLocalizations/{lid}",
                                 {"data": {"type": "appInfoLocalizations",
                                           "id": lid, "attributes": attrs}})
                print("ASC name try", candidate, status)
                if status < 300:
                    break
        else:
            call("POST", "/v1/appInfoLocalizations", {"data": {
                "type": "appInfoLocalizations",
                "attributes": {"locale": locale, **attrs},
                "relationships": {"appInfo": {"data": {
                    "type": "appInfos", "id": info_id}}}}})
    if ver_id:
        _, existing = call(
            "GET", f"/v1/appStoreVersions/{ver_id}/appStoreVersionLocalizations")
        by_locale = {l["attributes"]["locale"]: l for l in existing["data"]}
        for locale, folder in locs.items():
            m = f"fastlane/metadata/ios/{folder}"
            attrs = {"description": read(f"{m}/description.txt"),
                     "keywords": read(f"{m}/keywords.txt")[:100],
                     "promotionalText": read(f"{m}/promotional_text.txt")[:170],
                     "supportUrl": "https://roidnet.com",
                     "marketingUrl": "https://roidnet.com"}
            if locale in by_locale:
                lid = by_locale[locale]["id"]
                call("PATCH", f"/v1/appStoreVersionLocalizations/{lid}",
                     {"data": {"type": "appStoreVersionLocalizations",
                               "id": lid, "attributes": attrs}})
            else:
                call("POST", "/v1/appStoreVersionLocalizations", {"data": {
                    "type": "appStoreVersionLocalizations",
                    "attributes": {"locale": locale, **attrs},
                    "relationships": {"appStoreVersion": {"data": {
                        "type": "appStoreVersions", "id": ver_id}}}}})

    # Review detail + notes (proactive, Guideline 2.1).
    if ver_id:
        _, rd = call("GET", f"/v1/appStoreVersions/{ver_id}/appStoreReviewDetail")
        notes = read("store/app_review_notes.txt")
        attrs = {"contactFirstName": "Muhammad", "contactLastName": "RoidNet",
                 "contactEmail": "info@roidnet.com",
                 "contactPhone": "+905510185488",
                 "demoAccountRequired": False, "notes": notes}
        if rd.get("data"):
            rid = rd["data"]["id"]
            call("PATCH", f"/v1/appStoreReviewDetails/{rid}", {"data": {
                "type": "appStoreReviewDetails", "id": rid,
                "attributes": attrs}})
        else:
            call("POST", "/v1/appStoreReviewDetails", {"data": {
                "type": "appStoreReviewDetails", "attributes": attrs,
                "relationships": {"appStoreVersion": {"data": {
                    "type": "appStoreVersions", "id": ver_id}}}}})

    # Availability: all territories (175).
    _, terr = call("GET", "/v1/territories?limit=200", quiet=True)
    territory_ids = [t["id"] for t in terr["data"]]
    print("ASC territories", len(territory_ids))
    _, avail = call("GET", f"/v1/apps/{APP_ID}/appAvailabilityV2")
    if not avail.get("data"):
        call("POST", "/v2/appAvailabilities", {"data": {
            "type": "appAvailabilities",
            "attributes": {"availableInNewTerritories": True},
            "relationships": {
                "app": {"data": {"type": "apps", "id": APP_ID}},
                "territoryAvailabilities": {"data": [
                    {"type": "territoryAvailabilities", "id": "${new" + str(i) + "}"}
                    for i in range(len(territory_ids))]}}},
            "included": [{
                "type": "territoryAvailabilities", "id": "${new" + str(i) + "}",
                "attributes": {"available": True},
                "relationships": {"territory": {"data": {
                    "type": "territories", "id": tid}}}}
                for i, tid in enumerate(territory_ids)]})

    # Subscription group + subscriptions.
    _, groups = call("GET", f"/v1/apps/{APP_ID}/subscriptionGroups")
    group = groups["data"][0] if groups.get("data") else None
    if not group:
        _, created = call("POST", "/v1/subscriptionGroups", {"data": {
            "type": "subscriptionGroups",
            "attributes": {"referenceName": "Pro"},
            "relationships": {"app": {"data": {"type": "apps",
                                               "id": APP_ID}}}}})
        group = created.get("data", {})
    group_id = group.get("id")
    print("ASC subscription group", group_id)
    for locale, name in (("en-US", "Pro"), ("ar-SA", "برو")):
        call("POST", "/v1/subscriptionGroupLocalizations", {"data": {
            "type": "subscriptionGroupLocalizations",
            "attributes": {"locale": locale, "name": name},
            "relationships": {"subscriptionGroup": {"data": {
                "type": "subscriptionGroups", "id": group_id}}}}})

    _, subs = call("GET", f"/v1/subscriptionGroups/{group_id}/subscriptions")
    sub_by_pid = {s["attributes"]["productId"]: s for s in subs.get("data", [])}
    for suf, (_, apple_period) in PERIODS.items():
        pid = f"{PKG}.{suf}"
        sub = sub_by_pid.get(pid)
        if not sub:
            _, created = call("POST", "/v1/subscriptions", {"data": {
                "type": "subscriptions",
                "attributes": {"name": NAMES[suf][0], "productId": pid,
                               "subscriptionPeriod": apple_period,
                               "groupLevel": 1, "familySharable": False},
                "relationships": {"group": {"data": {
                    "type": "subscriptionGroups", "id": group_id}}}}})
            sub = created.get("data", {})
        sid = sub.get("id")
        print("ASC sub", suf, sid, sub.get("attributes", {}).get("state"))
        if not sid:
            continue
        for locale, name, desc in (("en-US", NAMES[suf][0], DESC[0]),
                                   ("ar-SA", NAMES[suf][1], DESC[1])):
            call("POST", "/v1/subscriptionLocalizations", {"data": {
                "type": "subscriptionLocalizations",
                "attributes": {"locale": locale, "name": name,
                               "description": desc},
                "relationships": {"subscription": {"data": {
                    "type": "subscriptions", "id": sid}}}}})
        # Price: USA price point matching the study price.
        _, points = call(
            "GET", f"/v1/subscriptions/{sid}/pricePoints"
                   "?filter[territory]=USA&limit=200", quiet=True)
        point = next((p for p in points.get("data", [])
                      if p["attributes"].get("customerPrice") == PRICES[suf]),
                     None)
        if point:
            call("POST", "/v1/subscriptionPrices", {"data": {
                "type": "subscriptionPrices",
                "attributes": {"preserveCurrentPrice": False},
                "relationships": {
                    "subscription": {"data": {"type": "subscriptions",
                                              "id": sid}},
                    "subscriptionPricePoint": {"data": {
                        "type": "subscriptionPricePoints",
                        "id": point["id"]}}}}})
        else:
            print("ASC sub price point NOT FOUND", suf, PRICES[suf],
                  [p["attributes"].get("customerPrice")
                   for p in points.get("data", [])][:10])
            FAIL.append(f"asc price {suf}")
        # Territories: all available.
        call("POST", "/v1/subscriptionAvailabilities", {"data": {
            "type": "subscriptionAvailabilities",
            "attributes": {"availableInNewTerritories": True},
            "relationships": {
                "subscription": {"data": {"type": "subscriptions",
                                          "id": sid}},
                "availableTerritories": {"data": [
                    {"type": "territories", "id": tid}
                    for tid in territory_ids]}}}})

    # Lifetime IAPs.
    _, iaps = call("GET", f"/v1/apps/{APP_ID}/inAppPurchasesV2?limit=50")
    iap_by_pid = {i["attributes"]["productId"]: i
                  for i in iaps.get("data", [])}
    for suf in ("pro_lifetime", "pro_lifetime_discount"):
        pid = f"{PKG}.{suf}"
        iap = iap_by_pid.get(pid)
        if not iap:
            _, created = call("POST", "/v2/inAppPurchases", {"data": {
                "type": "inAppPurchases",
                "attributes": {"name": NAMES[suf][0], "productId": pid,
                               "inAppPurchaseType": "NON_CONSUMABLE",
                               "familySharable": False},
                "relationships": {"app": {"data": {"type": "apps",
                                                   "id": APP_ID}}}}})
            iap = created.get("data", {})
        iid = iap.get("id")
        print("ASC iap", suf, iid, iap.get("attributes", {}).get("state"))
        if not iid:
            continue
        for locale, name, desc in (("en-US", NAMES[suf][0], DESC[0]),
                                   ("ar-SA", NAMES[suf][1], DESC[1])):
            call("POST", "/v1/inAppPurchaseLocalizations", {"data": {
                "type": "inAppPurchaseLocalizations",
                "attributes": {"locale": locale, "name": name,
                               "description": desc},
                "relationships": {"inAppPurchaseV2": {"data": {
                    "type": "inAppPurchases", "id": iid}}}}})
        point, url = None, (f"/v2/inAppPurchases/{iid}/pricePoints"
                            "?filter[territory]=USA&limit=200")
        points = {"data": []}
        while url and not point:
            _, points = call("GET", url, quiet=True)
            point = next((p for p in points.get("data", [])
                          if p["attributes"].get("customerPrice")
                          == PRICES[suf]), None)
            nxt = (points.get("links") or {}).get("next")
            url = nxt.replace(api, "") if nxt else None
        if point:
            call("POST", "/v1/inAppPurchasePriceSchedules", {"data": {
                "type": "inAppPurchasePriceSchedules",
                "relationships": {
                    "inAppPurchase": {"data": {"type": "inAppPurchases",
                                               "id": iid}},
                    "baseTerritory": {"data": {"type": "territories",
                                               "id": "USA"}},
                    "manualPrices": {"data": [{
                        "type": "inAppPurchasePrices", "id": "${newprice}"}]}}},
                "included": [{
                    "type": "inAppPurchasePrices", "id": "${newprice}",
                    "attributes": {"startDate": None},
                    "relationships": {"inAppPurchasePricePoint": {"data": {
                        "type": "inAppPurchasePricePoints",
                        "id": point["id"]}}}}]})
        else:
            print("ASC iap price point NOT FOUND", suf, PRICES[suf],
                  [p["attributes"].get("customerPrice")
                   for p in points.get("data", [])][:10])
            FAIL.append(f"asc iap price {suf}")
        call("POST", "/v1/inAppPurchaseAvailabilities", {"data": {
            "type": "inAppPurchaseAvailabilities",
            "attributes": {"availableInNewTerritories": True},
            "relationships": {
                "inAppPurchase": {"data": {"type": "inAppPurchases",
                                           "id": iid}},
                "availableTerritories": {"data": [
                    {"type": "territories", "id": tid}
                    for tid in territory_ids]}}}})

    # Read-back summary.
    _, infos = call("GET", f"/v1/apps/{APP_ID}/appInfos", quiet=True)
    info = infos["data"][0]
    _, locs2 = call("GET",
                    f"/v1/appInfos/{info['id']}/appInfoLocalizations",
                    quiet=True)
    print("ASC readback names",
          [(l["attributes"]["locale"], l["attributes"].get("name"))
           for l in locs2["data"]])
    _, vers = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions?limit=10",
                   quiet=True)
    print("ASC readback versions",
          [(v["attributes"].get("versionString"),
            v["attributes"].get("appStoreState"),
            v["attributes"].get("releaseType"),
            v["attributes"].get("copyright")) for v in vers["data"]])
    _, subs = call("GET", f"/v1/subscriptionGroups/{group_id}/subscriptions",
                   quiet=True)
    print("ASC readback subs",
          [(s["attributes"]["productId"], s["attributes"].get("state"))
           for s in subs.get("data", [])])
    _, iaps = call("GET", f"/v1/apps/{APP_ID}/inAppPurchasesV2?limit=50",
                   quiet=True)
    print("ASC readback iaps",
          [(i["attributes"]["productId"], i["attributes"].get("state"))
           for i in iaps.get("data", [])])
    _, avail = call("GET", f"/v1/apps/{APP_ID}/appAvailabilityV2", quiet=True)
    print("ASC readback availability", bool(avail.get("data")))


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    if which in ("all", "play", "products"):
        play()
    if which in ("all", "asc", "products"):
        asc()
    print("FAILURES", FAIL)
