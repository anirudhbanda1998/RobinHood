#!/usr/bin/env bash
# Email a markdown/text brief via macOS Mail.app (user must be signed into Mail).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BRIEF_PATH="${1:-}"
SUBJECT_SUFFIX="${2:-Daily brief}"

if [[ -z "$BRIEF_PATH" || ! -f "$BRIEF_PATH" ]]; then
  echo "Usage: $0 path/to/brief.md [subject suffix]" >&2
  exit 1
fi

if [[ ! -f "$ROOT/advisor.config.json" ]]; then
  echo "Missing advisor.config.json" >&2
  exit 1
fi

TO="$(jq -r '.email.to // empty' "$ROOT/advisor.config.json")"
ENABLED="$(jq -r '.email.enabled // false' "$ROOT/advisor.config.json")"
PREFIX="$(jq -r '.email.subject_prefix // "[RH Advisor]"' "$ROOT/advisor.config.json")"
FROM_NAME="$(jq -r '.email.from_name // "Robinhood Daily Advisor"' "$ROOT/advisor.config.json")"

if [[ "$ENABLED" != "true" ]]; then
  echo "Email disabled in advisor.config.json (email.enabled=false)."
  exit 0
fi

if [[ -z "$TO" || "$TO" == *"REPLACE_WITH_YOUR_EMAIL"* || "$TO" == *"example.com"* ]]; then
  echo "Set a real email in advisor.config.json → email.to" >&2
  exit 2
fi

SUBJECT="${PREFIX} ${SUBJECT_SUFFIX}"
BODY="$(cat "$BRIEF_PATH")"

# Escape for AppleScript string
BODY_ESC="${BODY//\\/\\\\}"
BODY_ESC="${BODY_ESC//\"/\\\"}"
SUBJECT_ESC="${SUBJECT//\"/\\\"}"
TO_ESC="${TO//\"/\\\"}"

osascript <<APPLESCRIPT
tell application "Mail"
  set newMessage to make new outgoing message with properties {subject:"${SUBJECT_ESC}", content:"${BODY_ESC}", visible:false}
  tell newMessage
    make new to recipient at end of to recipients with properties {address:"${TO_ESC}"}
    send
  end tell
end tell
APPLESCRIPT

echo "Sent to ${TO}: ${SUBJECT}"
echo "Source: ${BRIEF_PATH}"
