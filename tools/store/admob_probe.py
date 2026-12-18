#!/usr/bin/env python3
"""Try AdMob API: list apps, and attempt create for collage.arabic.
Known account-wide 403 on create; this documents it live. Prints ids only."""
import json, os, urllib.request, urllib.error, urllib.parse
# OAuth refresh
data=urllib.parse.urlencode({
 "client_id":os.environ.get("ADMOB_CLIENT_ID",""),
 "client_secret":os.environ.get("ADMOB_CLIENT_SECRET",""),
 "refresh_token":os.environ.get("ADMOB_REFRESH_TOKEN",""),
 "grant_type":"refresh_token"}).encode()
try:
    with urllib.request.urlopen(urllib.request.Request("https://oauth2.googleapis.com/token",data=data),timeout=60) as r:
        tok=json.loads(r.read())["access_token"]
except Exception as e:
    print("ADMOB oauth failed:",type(e).__name__,str(e)[:200]); raise SystemExit(0)
def call(method,path,body=None):
    req=urllib.request.Request("https://admob.googleapis.com/v1beta"+path if method=="POST" else "https://admob.googleapis.com/v1"+path,
        data=json.dumps(body).encode() if body else None,method=method,
        headers={"Authorization":"Bearer "+tok,"Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(req,timeout=60) as r: return r.status,json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code,e.read().decode("utf-8","replace")[:500]
s,d=call("GET","/accounts")
print("ADMOB accounts",s,str(d)[:300])
acct=None
if isinstance(d,dict) and d.get("account"): acct=d["account"][0]["name"]
if acct:
    s,d=call("GET",f"/{acct}/apps?pageSize=100")
    apps=d.get("apps",[]) if isinstance(d,dict) else []
    print("ADMOB apps total(page)",s,len(apps))
    matches=[a for a in apps if "collage" in json.dumps(a).lower()]
    print("ADMOB collage matches",[(a.get("name"),a.get("appId"),a.get("platform")) for a in matches])
    s,d=call("GET",f"/{acct}/adUnits?pageSize=1000")
    units=d.get("adUnits",[]) if isinstance(d,dict) else []
    print("ADMOB units total(page)",s,len(units))
    names={a.get("name") for a in matches}
    for u in units:
        if u.get("appId") in {a.get("appId") for a in matches} or "collage" in json.dumps(u).lower():
            print("ADMOB unit",u.get("appId"),u.get("adUnitId"),u.get("displayName"),u.get("adFormat"))
    for platform in () if matches else ("ANDROID","IOS"):
        body={"platform":platform,"manualAppInfo":{"displayName":"Arabic Photo Collage"}}
        s,d=call("POST",f"/{acct}/apps",body)
        print("ADMOB create",platform,s,str(d)[:400])
