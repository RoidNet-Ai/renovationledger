#!/usr/bin/env python3
"""Pin this app's real AdMob ids by exact name + platform.

Verified live 2026-12-30 (audit run 52790811245): Android and iOS
records exist under the exact name "renovationledger", five units
each (Banner, Interstitial, Rewarded, Native, App open), unlinked
until the store listings publish. This script fetches them from the
AdMob API, masks every value, writes ADMOB_* to GITHUB_ENV, and sets
the repo secrets the shared release workflow injects when a GH_TOKEN
with secrets permission is present. Full ids are never printed.
"""
import collections
import json
import os
import subprocess
import sys
import urllib.parse
import urllib.request

EXACT_NAME = os.environ.get("ADMOB_EXACT_NAME", "renovationledger")
FORMATS = {
    "BANNER": "BANNER",
    "INTERSTITIAL": "INTERSTITIAL",
    "REWARDED": "REWARDED",
    "NATIVE": "NATIVE",
    "APP_OPEN": "APP_OPEN",
}
PLATFORMS = {"ANDROID": "ANDROID", "IOS": "IOS"}


def main() -> int:
    missing = [n for n in ("ADMOB_CLIENT_ID", "ADMOB_CLIENT_SECRET",
                           "ADMOB_REFRESH_TOKEN") if not os.environ.get(n)]
    if missing:
        print("ADMOB_PIN missing_secrets", ",".join(missing))
        return 1
    data = urllib.parse.urlencode({
        "client_id": os.environ["ADMOB_CLIENT_ID"].strip(),
        "client_secret": os.environ["ADMOB_CLIENT_SECRET"].strip(),
        "refresh_token": os.environ["ADMOB_REFRESH_TOKEN"].strip(),
        "grant_type": "refresh_token",
    }).encode()
    tok = json.load(urllib.request.urlopen(
        "https://oauth2.googleapis.com/token", data=data))["access_token"]

    def get(path):
        req = urllib.request.Request(
            "https://admob.googleapis.com" + path,
            headers={"Authorization": "Bearer " + tok})
        return json.load(urllib.request.urlopen(req))

    acc = get("/v1/accounts")["account"][0]["name"]

    def listall(kind, key):
        out, page = [], ""
        while True:
            q = "?pageSize=1000" + (
                ("&pageToken=" + urllib.parse.quote(page)) if page else "")
            d = get(f"/v1/{acc}/{kind}{q}")
            out += d.get(key, [])
            page = d.get("nextPageToken", "")
            if not page:
                return out

    def app_name(a):
        return (a.get("displayName") or
                (a.get("manualAppInfo") or {}).get("displayName") or
                (a.get("linkedAppInfo") or {}).get("displayName") or "")
    def app_store_id(a):
        return ((a.get("linkedAppInfo") or {}).get("appStoreId") or "")
    apps = [a for a in listall("apps", "apps")
            if app_name(a) == EXACT_NAME
            or app_store_id(a) == "com.roidnet." + EXACT_NAME]
    units = listall("adUnits", "adUnits")
    byapp = collections.defaultdict(list)
    for unit in units:
        byapp[unit.get("appId")].append(unit)

    pinned = {}
    problems = []
    for platform in PLATFORMS:
        match = [a for a in apps if a.get("platform") == platform]
        if len(match) != 1:
            problems.append(f"{platform}: {len(match)} apps named {EXACT_NAME}")
            continue
        app = match[0]
        pinned[f"ADMOB_APP_ID_{platform}"] = app["appId"]
        own = {u.get("adFormat"): u for u in byapp.get(app["appId"], [])}
        for fmt, suffix in FORMATS.items():
            unit = own.get(fmt)
            if unit is None:
                problems.append(f"{platform}: missing {fmt} unit")
            else:
                pinned[f"ADMOB_{suffix}_{platform}"] = unit["adUnitId"]
        print(f"ADMOB_PIN platform={platform} "
              f"approval={app.get('appApprovalState')} units={len(own)}")
    if problems:
        print("ADMOB_PIN FAILED", "; ".join(problems))
        return 1

    env_file = os.environ.get("GITHUB_ENV")
    for name, value in sorted(pinned.items()):
        print(f"::add-mask::{value}")
        if env_file:
            with open(env_file, "a", encoding="utf-8") as fh:
                fh.write(f"{name}={value}\n")
    print(f"ADMOB_PIN pinned={len(pinned)} names={','.join(sorted(pinned))}")

    if os.environ.get("GH_TOKEN"):
        repo = os.environ.get("TARGET_REPO") or os.environ.get("GITHUB_REPOSITORY", "")
        for name, value in sorted(pinned.items()):
            subprocess.run(
                ["gh", "secret", "set", name, "--repo", repo],
                input=value, text=True, check=True)
        print("ADMOB_PIN repo secrets updated")
    else:
        print("ADMOB_PIN WARNING no GH_TOKEN: ids verified and exported "
              "to this job only; repo secrets were not updated")
    return 0


if __name__ == "__main__":
    sys.exit(main())
