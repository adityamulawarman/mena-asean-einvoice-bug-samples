#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${VALIDATOR_URL:-https://aditya-mulawarman--mena-asean-einvoice-validator.apify.actor/validate}"
TOKEN="${APIFY_TOKEN:-}"

if [[ -z "$TOKEN" ]]; then
  echo "Set APIFY_TOKEN first (free tier includes \$5 credit = ~415 invoices)."
  echo "Or pass VALIDATOR_URL to point at your own self-hosted validator."
  exit 1
fi

for f in samples/*.xml samples/*.json; do
  echo "=== $f ==="
  payload=$(python3 -c 'import json,sys; print(json.dumps({"content": open(sys.argv[1], encoding="utf-8").read()}))' "$f")
  curl -sS -X POST "$ENDPOINT" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" | python3 -c '
import json, sys
d = json.load(sys.stdin)
print(f"verdict={d[\"verdict\"]} profile={d[\"profileDetected\"]} errors={len(d[\"errors\"])}")
for e in d["errors"][:3]:
    print(f"  - [{e[\"severity\"]}] {e[\"ruleId\"]}: {e[\"fixHint\"]}")
'
done
