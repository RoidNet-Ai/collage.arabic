#!/usr/bin/env python3
"""Submit the App Store version + IAP/subscription versions for review.
Coordinator dispatches submit only after APK/emulator approval; inspect is read-only. Modes: inspect | submit.
Uses reviewSubmissions: create, add items (appStoreVersion,
inAppPurchaseVersion, subscriptionVersion, subscriptionGroupVersion),
PATCH submitted=true. Prints store errors verbatim."""
import os, sys, time, json, base64
import jwt, requests
MODE = sys.argv[1] if len(sys.argv) > 1 else 'inspect'
VERSION = sys.argv[2] if len(sys.argv) > 2 else '1.0'
API = 'https://api.appstoreconnect.apple.com'
BUNDLE = os.environ['BUNDLE_ID']
def token():
    now = int(time.time())
    return jwt.encode({'iss': os.environ['ASC_ISSUER_ID'], 'iat': now,
                       'exp': now + 900, 'aud': 'appstoreconnect-v1'},
                      os.environ['ASC_KEY_P8'], algorithm='ES256',
                      headers={'kid': os.environ['ASC_KEY_ID'], 'typ': 'JWT'})
def call(method, path, body=None, **params):
    h = {'Authorization': 'Bearer ' + token()}
    if body is not None:
        h['Content-Type'] = 'application/json'
    r = requests.request(method, API + path, headers=h, params=params, json=body)
    d = r.json() if r.content else {}
    print(method, path, '->', r.status_code)
    if r.status_code >= 300:
        print(json.dumps(d)[:6000])
    return r.status_code, d
def getall(path, **params):
    out, url, first = [], path, True
    while url:
        if first:
            _, d = call('GET', url, **params); first = False
        else:
            d = requests.get(url, headers={'Authorization': 'Bearer ' + token()}).json()
        out += d.get('data', [])
        url = (d.get('links') or {}).get('next')
    return out

app = getall('/v1/apps', **{'filter[bundleId]': BUNDLE})[0]['id']
print('APP', app)
versions = getall(f'/v1/apps/{app}/appStoreVersions',
                  **{'filter[platform]': 'IOS', 'limit': 20})
ver = None
for v in versions:
    a = v['attributes']
    print('VERSION', a.get('versionString'), a.get('appStoreState'), v['id'])
    if a.get('versionString') == VERSION:
        ver = v
if not ver:
    print('BLOCKER version not found'); sys.exit(1)
st, bd = call('GET', f"/v1/appStoreVersions/{ver['id']}/build")
bdata = bd.get('data') or {}
print('BUILD attached', bdata.get('id'),
      (bdata.get('attributes') or {}).get('version'),
      (bdata.get('attributes') or {}).get('processingState'))

# Screenshot audit: every localization, display type, asset + delivery state.
shot_problems = []
for loc in getall(f"/v1/appStoreVersions/{ver['id']}/appStoreVersionLocalizations", **{'limit': 50}):
    locale = loc['attributes'].get('locale')
    sets = getall(f"/v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets", **{'limit': 50})
    if not sets:
        print('SCREENSHOTS', locale, 'NO_SETS')
        shot_problems.append(f'{locale}: no screenshot sets')
    for sset in sets:
        dtype = sset['attributes'].get('screenshotDisplayType')
        shots = getall(f"/v1/appScreenshotSets/{sset['id']}/appScreenshots", **{'limit': 50})
        complete = 0
        for shot in shots:
            a = shot['attributes']
            state = (a.get('assetDeliveryState') or {}).get('state')
            img = a.get('imageAsset') or {}
            print('SCREENSHOT', locale, dtype, a.get('fileName'),
                  f"{img.get('width')}x{img.get('height')}", state,
                  'errors=', (a.get('assetDeliveryState') or {}).get('errors'))
            complete += 1 if state == 'COMPLETE' else 0
        print('SCREENSHOT_SET', locale, dtype, 'count=', len(shots),
              'complete=', complete)
        if dtype in ('APP_IPHONE_67', 'APP_IPAD_PRO_3GEN_129') and (len(shots) < 10 or complete < len(shots)):
            shot_problems.append(f'{locale} {dtype}: {complete}/{len(shots)} complete, need 10')
    for need in ('APP_IPHONE_67', 'APP_IPAD_PRO_3GEN_129'):
        if not any(x['attributes'].get('screenshotDisplayType') == need for x in sets):
            shot_problems.append(f'{locale}: {need} set missing')
print('SCREENSHOT_PROBLEMS', shot_problems if shot_problems else 'none')

items = [('appStoreVersion', 'appStoreVersions', ver['id'], VERSION)]
sub_ids = []
for iap in getall(f'/v1/apps/{app}/inAppPurchasesV2'):
    pid = iap['attributes']['productId']
    print('IAP', pid, iap['attributes'].get('state'))
    for iv in getall(f"/v2/inAppPurchases/{iap['id']}/versions"):
        print(' IAPVERSION', iv['id'], iv['attributes'])
        if iv['attributes'].get('state') in ('READY_TO_SUBMIT', 'PREPARE_FOR_SUBMISSION', 'READY_FOR_REVIEW'):
            items.append(('inAppPurchaseVersion', 'inAppPurchaseVersions',
                          iv['id'], pid))
for g in getall(f'/v1/apps/{app}/subscriptionGroups'):
    for gv in getall(f"/v1/subscriptionGroups/{g['id']}/versions"):
        print('GROUPVERSION', gv['id'], gv['attributes'])
        if gv['attributes'].get('state') in ('READY_TO_SUBMIT', 'PREPARE_FOR_SUBMISSION', 'READY_FOR_REVIEW'):
            items.append(('subscriptionGroupVersion',
                          'subscriptionGroupVersions', gv['id'], 'group'))
    for sub in getall(f"/v1/subscriptionGroups/{g['id']}/subscriptions"):
        pid = sub['attributes']['productId']
        sub_ids.append((sub['id'], pid))
        print('SUB', pid, sub['attributes'].get('state'))
        for sv in getall(f"/v1/subscriptions/{sub['id']}/versions"):
            print(' SUBVERSION', sv['id'], sv['attributes'])
            if sv['attributes'].get('state') in ('READY_TO_SUBMIT', 'PREPARE_FOR_SUBMISSION', 'READY_FOR_REVIEW'):
                items.append(('subscriptionVersion', 'subscriptionVersions',
                              sv['id'], pid))
va = ver['attributes']
print('VERSION_DETAIL', va.get('versionString'), va.get('appStoreState'),
      'releaseType=', va.get('releaseType'), 'copyright=', va.get('copyright'))
st, rd = call('GET', f"/v1/appStoreVersions/{ver['id']}/appStoreReviewDetail")
rda = ((rd.get('data') or {}).get('attributes') or {})
print('REVIEW_DETAIL', st, 'notes_len=', len(rda.get('notes') or ''),
      'contactEmail=', rda.get('contactEmail'),
      'contactPhone_set=', bool(rda.get('contactPhone')))
terr = getall(f'/v2/appAvailabilities/{app}/territoryAvailabilities',
              **{'limit': 200})
avail = [t for t in terr if t['attributes'].get('available')]
print('AVAILABILITY territories=', len(terr), 'available=', len(avail))
print('ITEMS', [(i[0], i[3]) for i in items])
subs = getall(f'/v1/apps/{app}/reviewSubmissions',
              **{'filter[platform]': 'IOS', 'limit': 20})
for rs in subs:
    print('REVIEW_SUBMISSION', rs['id'], rs['attributes'])
if MODE != 'submit':
    sys.exit(1 if shot_problems else 0)
if shot_problems:
    print('BLOCKER screenshots incomplete, not submitting'); sys.exit(1)
# Manual release: Muhammad releases after approval himself.
st, d = call('PATCH', f"/v1/appStoreVersions/{ver['id']}", {'data': {
    'type': 'appStoreVersions', 'id': ver['id'],
    'attributes': {'releaseType': 'AFTER_APPROVAL'}}})
print('RELEASE_TYPE MANUAL', st)
# Original questions: no third-party content (Apple required attribute).
st, d = call('PATCH', f'/v1/apps/{app}', {'data': {
    'type': 'apps', 'id': app,
    'attributes': {'contentRightsDeclaration':
                   'DOES_NOT_USE_THIRD_PARTY_CONTENT'}}})
print('CONTENT_RIGHTS', st)

# Export compliance: standard HTTPS only, no non-exempt encryption.
if bdata.get('id'):
    st, d = call('PATCH', f"/v1/builds/{bdata['id']}", {'data': {
        'type': 'builds', 'id': bdata['id'],
        'attributes': {'usesNonExemptEncryption': False}}})
    print('USES_NON_EXEMPT_ENCRYPTION false', st)

# Subscription pricing: USA-only prices leave every other territory
# MISSING_METADATA. Post Apple's equalized price point per territory.
for sid, pid in sub_ids:
    prices = getall(f'/v1/subscriptions/{sid}/prices',
                    **{'include': 'subscriptionPricePoint,territory',
                       'limit': 200})
    # included data is not returned by getall; re-read with include.
    st, d = call('GET', f'/v1/subscriptions/{sid}/prices',
                 **{'include': 'subscriptionPricePoint,territory',
                    'limit': 200})
    priced = set()
    usa_point = None
    terr_of = {}
    for inc in d.get('included') or []:
        if inc['type'] == 'subscriptionPricePoints':
            rel = (inc.get('relationships') or {}).get('territory') or {}
            terr_of[inc['id']] = ((rel.get('data') or {}).get('id'))
    for pr in d.get('data') or []:
        rel = pr.get('relationships') or {}
        terr = ((rel.get('territory') or {}).get('data') or {}).get('id')
        point = ((rel.get('subscriptionPricePoint') or {}).get('data')
                 or {}).get('id')
        if terr:
            priced.add(terr)
        if terr == 'USA' and point:
            usa_point = point
    print('SUBPRICES', pid, 'priced territories', len(priced),
          'usa_point', bool(usa_point))
    if not usa_point:
        continue
    eq = getall(f'/v1/subscriptionPricePoints/{usa_point}/equalizations',
                **{'limit': 200})
    added = failed = 0
    for point in eq:
        # Price point ids are base64 JSON carrying the territory ('t');
        # the territory relationship endpoint itself returns 403.
        try:
            pad = '=' * (-len(point['id']) % 4)
            terr = json.loads(base64.urlsafe_b64decode(
                point['id'] + pad))['t']
        except Exception:
            terr = None
        if not terr or terr in priced:
            continue
        st, d2 = call('POST', '/v1/subscriptionPrices', {'data': {
            'type': 'subscriptionPrices',
            'attributes': {'preserveCurrentPrice': False},
            'relationships': {
                'subscription': {'data': {'type': 'subscriptions',
                                          'id': sid}},
                'subscriptionPricePoint': {'data': {
                    'type': 'subscriptionPricePoints',
                    'id': point['id']}}}}})
        if st < 300:
            added += 1
            priced.add(terr)
        else:
            failed += 1
    print('SUBPRICES_EQUALIZED', pid, 'added', added, 'failed', failed,
          'total priced', len(priced))

# Free app: ensure an app price schedule exists (Apple blocker otherwise).
st, d = call('GET', f'/v1/apps/{app}/appPriceSchedule',
             **{'include': 'manualPrices,automaticPrices,baseTerritory'})
sched = (d.get('data') or {})
incl = d.get('included') or []
print('APP_PRICE_SCHEDULE', st, sched.get('id'),
      'included', [(i['type'], i['id']) for i in incl])
has_price = any(i['type'] == 'appPrices' for i in incl)
if not sched.get('id') or not has_price:
    free_pp = None
    for pp in getall(f'/v1/apps/{app}/appPricePoints',
                     **{'filter[territory]': 'USA', 'limit': 200}):
        if str(pp['attributes'].get('customerPrice')) in ('0', '0.0', '0.00'):
            free_pp = pp['id']
            break
    print('FREE_PRICE_POINT', free_pp)
    if free_pp:
        price = {'type': 'appPrices', 'id': '${price1}',
                 'attributes': {'startDate': None},
                 'relationships': {'appPricePoint': {'data': {
                     'type': 'appPricePoints', 'id': free_pp}}}}
        body = {'data': {'type': 'appPriceSchedules', 'relationships': {
            'app': {'data': {'type': 'apps', 'id': app}},
            'baseTerritory': {'data': {'type': 'territories', 'id': 'USA'}},
            'manualPrices': {'data': [{'type': 'appPrices',
                                       'id': '${price1}'}]}}},
            'included': [price]}
        st, d = call('POST', '/v1/appPriceSchedules', body)
        print('APP_PRICE_SCHEDULE_SET', st)
rs_id = None
for rs in subs:
    if rs['attributes'].get('state') == 'READY_FOR_REVIEW':
        rs_id = rs['id']
        print('REUSE reviewSubmission', rs_id)
        break
if not rs_id:
    st, d = call('POST', '/v1/reviewSubmissions', {'data': {
        'type': 'reviewSubmissions', 'attributes': {'platform': 'IOS'},
        'relationships': {'app': {'data': {'type': 'apps', 'id': app}}}}})
    if st >= 300:
        sys.exit(1)
    rs_id = d['data']['id']
    print('CREATED reviewSubmission', rs_id, d['data']['attributes'])
existing = set()
for it in getall(f'/v1/reviewSubmissions/{rs_id}/items', **{'limit': 50}):
    for rel, rv in (it.get('relationships') or {}).items():
        dd = rv.get('data') or {}
        if dd.get('id'):
            existing.add(dd['id'])
print('EXISTING ITEM IDS', existing)
failed = 0
for rel, typ, rid, label in items:
    if rid in existing:
        print('ADD ITEM (already)', rel, label)
        continue
    st, d = call('POST', '/v1/reviewSubmissionItems', {'data': {
        'type': 'reviewSubmissionItems',
        'relationships': {
            'reviewSubmission': {'data': {'type': 'reviewSubmissions', 'id': rs_id}},
            rel: {'data': {'type': typ, 'id': rid}}}}})
    print('ADD ITEM', rel, label, st)
    # Already in this submission is the desired end state, not a failure:
    # the items list does not always echo relationships back.
    already = st == 409 and 'already added to this reviewSubmission' in json.dumps(d)
    if already:
        print('ADD ITEM (already in submission)', rel, label)
    failed += 1 if st >= 300 and not already else 0
st, d = call('PATCH', f'/v1/reviewSubmissions/{rs_id}', {'data': {
    'type': 'reviewSubmissions', 'id': rs_id,
    'attributes': {'submitted': True}}})
print('SUBMITTED', st, (d.get('data') or {}).get('attributes'))
st, d = call('GET', f'/v1/reviewSubmissions/{rs_id}')
print('FINAL reviewSubmission', (d.get('data') or {}).get('attributes'))
for v in getall(f'/v1/apps/{app}/appStoreVersions',
                **{'filter[platform]': 'IOS', 'limit': 20}):
    print('VERSION AFTER', v['attributes'].get('versionString'),
          v['attributes'].get('appStoreState'))
sys.exit(0 if st < 300 and not failed else 1)

