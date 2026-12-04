#!/usr/bin/env bash
set -euo pipefail

SELF="scripts/check-stream-compliance.sh"
failed=0

check_absent() {
  local label="$1"
  shift
  local hits
  hits=$(git grep -nIiE "$@" -- . ":!$SELF" || true)
  if [[ -n "$hits" ]]; then
    echo "FAIL [$label]:" >&2
    sed 's/^/  /' <<<"$hits" >&2
    failed=1
  fi
}

# 1. Zero GPL/LGPL/AGPL or Moonlight copyleft code references
check_absent "copyleft / moonlight source contamination" \
  'moonlight-common-c|moonlight-ios|GPLv3|GNU GENERAL PUBLIC LICENSE|limelight-common|LiStartConnection'

# 2. Zero third-party game trademarks / legacy identifiers (App Store 4.2.7 & Trademark hygiene)
check_absent "third-party game trademarks or legacy brand traces" \
  'world of warcraft|blizzard|battle\.net|netease|魔兽世界|魔兽助手|暴雪|网易|i·wow|iwow|moshou|tianya|47\.101\.137\.29|871163\.xyz'

# 3. Zero external payment bypass links inside iOS app/library source code (App Store 3.1.1 IAP compliance)
hits_iap=$(git grep -nIiE 'buy\.stripe\.com|checkout\.paddle\.com|afdian\.com|发卡网|卡密' -- App/ Sources/ || true)
if [[ -n "$hits_iap" ]]; then
  echo "FAIL [external IAP bypass payment links in App/ or Sources/]:" >&2
  sed 's/^/  /' <<<"$hits_iap" >&2
  failed=1
fi

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

echo "check-stream-compliance: PASS (zero copyleft, zero third-party trademarks, zero IAP bypass in App/Sources across $(git ls-files | wc -l | tr -d ' ') files)"
