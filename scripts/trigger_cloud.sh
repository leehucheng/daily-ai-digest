#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
REPO="leehucheng/daily-ai-digest"
TODAY_TW="$(TZ=Asia/Taipei date +%Y-%m-%d)"
NOW_TW="$(TZ=Asia/Taipei date '+%Y-%m-%d %H:%M:%S')"

# Skip dispatch if today's issue was already published on GitHub (e.g. cloud backup ran while Mac slept)
if gh api "repos/${REPO}/contents/docs/archive/${TODAY_TW}.json" --silent >/dev/null 2>&1; then
  echo "[${NOW_TW}] ${TODAY_TW} already published on GitHub; skip dispatch."
  exit 0
fi

# Retry briefly on wake if Wi-Fi is still reconnecting
for attempt in 1 2 3; do
  if gh workflow run daily-digest.yml --repo "${REPO}"; then
    echo "[${NOW_TW}] Dispatched daily-digest.yml (attempt ${attempt}) for ${TODAY_TW}."
    exit 0
  fi
  sleep 10
done

echo "[${NOW_TW}] ERROR: Failed to dispatch daily-digest.yml after 3 attempts." >&2
exit 1
