#!/usr/bin/env python3
"""
FieldDogWater Free ASO Ranking Tracker (Apple Public iTunes Search & Lookup API)
Usage: python3 aso/track_aso_rankings.py
"""
import csv
import datetime
import json
import os
import urllib.parse
import urllib.request

APP_ID = 6804364875
KEYWORDS = [
    ("us", "fielddogwater"),
    ("us", "water tracker"),
    ("us", "water reminder"),
    ("us", "drink water"),
    ("us", "hydration reminder"),
    ("us", "daily water tracker"),
    ("us", "water intake"),
    ("us", "drinking water reminder"),
    ("us", "cute water tracker"),
    ("us", "dog water reminder"),
    ("tw", "田園犬喝水"),
    ("tw", "喝水提醒"),
    ("tw", "喝水紀錄"),
    ("tw", "飲水追蹤"),
    ("tw", "喝水打卡"),
    ("tw", "可愛喝水提醒"),
]


def fetch_json(url: str) -> dict:
    with urllib.request.urlopen(url, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main():
    today = datetime.date.today().isoformat()
    out_dir = os.path.dirname(os.path.abspath(__file__))
    out_csv = os.path.join(out_dir, f"aso_rankings_{today}.csv")

    meta = {}
    for cc in ("us", "tw"):
        d = fetch_json(f"https://itunes.apple.com/lookup?id={APP_ID}&country={cc}")
        r = d["results"][0] if d.get("results") else {}
        meta[cc] = {
            "version": r.get("version", ""),
            "rating": r.get("averageUserRating", 0),
            "reviews": r.get("userRatingCount", 0),
            "screenshots": len(r.get("screenshotUrls", [])),
        }

    rows = []
    for cc, kw in KEYWORDS:
        q = urllib.parse.urlencode({"term": kw, "country": cc, "entity": "software", "limit": 50})
        d = fetch_json(f"https://itunes.apple.com/search?{q}")
        res = d.get("results", [])
        rank = next((i + 1 for i, x in enumerate(res) if x.get("trackId") == APP_ID), ">50")
        top3 = " | ".join(x.get("trackName", "")[:30] for x in res[:3])
        rows.append({
            "date": today,
            "storefront": cc.upper(),
            "keyword": kw,
            "rank_top50": rank,
            "version": meta[cc]["version"],
            "rating": meta[cc]["rating"],
            "review_count": meta[cc]["reviews"],
            "screenshot_count": meta[cc]["screenshots"],
            "top3_competitors": top3,
        })

    with open(out_csv, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    print(f"Saved {len(rows)} rows to {out_csv}")


if __name__ == "__main__":
    main()
