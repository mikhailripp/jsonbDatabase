import json
import os
import sys
import time
import urllib.parse
import urllib.request

API_KEY = os.environ.get("GUARDIAN_API_KEY")
if not API_KEY:
    sys.exit("insert GUARDIAN_API_KEY='your key' python3 download_guardian.py")

MAX_PAGES = 500
BASE_URL = "https://content.guardianapis.com/search"
OUT_FILE = "guardian.jsonl"

count = 0

with open(OUT_FILE, "w", encoding="utf-8") as out:
    for page in range(1, MAX_PAGES + 1):
        params = urllib.parse.urlencode({
            "api-key": API_KEY,
            "type": "article",
            "to-date": "2026-11-30",
            "page-size": 50,
            "page": page,
            "show-fields": "headline,trailText,byline,bodyText,wordcount,lang",
            "show-tags": "keyword,contributor",
        })
        with urllib.request.urlopen(f"{BASE_URL}?{params}", timeout=25) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
        results = payload["response"].get("results", [])
        for item in results:
            out.write(json.dumps(item, ensure_ascii=False) + "\n")
            count += 1
        time.sleep(1.05)

print(f"Done {count}")