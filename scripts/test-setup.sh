#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PASS=0
FAIL=0

pass() { echo "PASS  $1"; PASS=$((PASS + 1)); }
fail() { echo "FAIL  $1"; FAIL=$((FAIL + 1)); }

echo "Robinhood Agent — setup tests"
echo "Project: $ROOT"
echo

# --- Local file checks ---
if [[ -f .cursor/mcp.json ]]; then
  pass ".cursor/mcp.json exists"
else
  fail ".cursor/mcp.json missing"
fi

if [[ -f strategy.config.json ]]; then
  pass "strategy.config.json exists"
else
  fail "strategy.config.json missing"
fi

if [[ -f .cursor/skills/robinhood-trading/SKILL.md ]]; then
  pass "robinhood-trading skill exists"
else
  fail "robinhood-trading skill missing"
fi

if [[ -f .cursor/skills/robinhood-momentum-strategy/SKILL.md ]]; then
  pass "robinhood-momentum-strategy skill exists"
else
  fail "robinhood-momentum-strategy skill missing"
fi

if [[ -f .cursor/rules/robinhood-agent.mdc ]]; then
  pass "robinhood-agent rules exist"
else
  fail "robinhood-agent rules missing"
fi

# --- JSON validation ---
if jq empty .cursor/mcp.json 2>/dev/null; then
  pass "mcp.json is valid JSON"
else
  fail "mcp.json is invalid JSON"
fi

if jq empty strategy.config.json 2>/dev/null; then
  pass "strategy.config.json is valid JSON"
else
  fail "strategy.config.json is invalid JSON"
fi

# --- MCP config ---
MCP_URL="$(jq -r '.mcpServers["robinhood-trading"].url // empty' .cursor/mcp.json)"
if [[ "$MCP_URL" == "https://agent.robinhood.com/mcp/trading" ]]; then
  pass "Robinhood MCP URL is correct"
else
  fail "Robinhood MCP URL unexpected: ${MCP_URL:-<empty>}"
fi

# --- Strategy config ---
PROFILE="$(jq -r '.profile // empty' strategy.config.json)"
MAX_POS="$(jq -r '.capital.max_single_position_pct // empty' strategy.config.json)"
MIN_SCORE="$(jq -r '.screening.min_score_to_propose_trade // empty' strategy.config.json)"
APPROVAL="$(jq -r '.automation.require_user_approval_before_every_trade // empty' strategy.config.json)"

if [[ "$PROFILE" == "medium-high-risk" ]]; then
  pass "strategy profile = medium-high-risk"
else
  fail "strategy profile unexpected: ${PROFILE:-<empty>}"
fi

if [[ "$MAX_POS" == "15" ]]; then
  pass "max position size = 15%"
else
  fail "max position size unexpected: ${MAX_POS:-<empty>}"
fi

if [[ "$MIN_SCORE" == "7" ]]; then
  pass "min trade score = 7/10"
else
  fail "min trade score unexpected: ${MIN_SCORE:-<empty>}"
fi

if [[ "$APPROVAL" == "true" ]]; then
  pass "user approval required before trades"
else
  fail "user approval flag not enabled"
fi

# --- Weight sum ---
WEIGHT_SUM="$(jq '[.analysis_weights | to_entries[].value] | add' strategy.config.json)"
if awk "BEGIN { exit !($WEIGHT_SUM >= 0.99 && $WEIGHT_SUM <= 1.01) }"; then
  pass "analysis weights sum to 1.0 ($WEIGHT_SUM)"
else
  fail "analysis weights should sum to 1.0, got $WEIGHT_SUM"
fi

# --- Network probe (optional but useful) ---
echo
echo "Network probe (Robinhood MCP endpoint)..."
HTTP_CODE="$(curl -sS -o /dev/null -w '%{http_code}' -X POST "$MCP_URL" \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"robinhood-agent-test","version":"0.1.0"}}}' \
  2>/dev/null || echo "000")"

case "$HTTP_CODE" in
  401|403|200|406)
    pass "Robinhood MCP reachable (HTTP $HTTP_CODE — auth required is expected)"
    ;;
  000)
    fail "Robinhood MCP unreachable (network error)"
    ;;
  *)
    fail "Robinhood MCP unexpected HTTP $HTTP_CODE"
    ;;
esac

echo
echo "----------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
echo "----------------------------------------"

if [[ "$FAIL" -gt 0 ]]; then
  echo
  echo "Fix failures above, then re-run: ./scripts/test-setup.sh"
  exit 1
fi

echo
echo "Local setup looks good."
echo
echo "Next steps (require Cursor, not terminal):"
echo "  1. Open this folder in Cursor"
echo "  2. Settings → Tools & MCPs → Connect robinhood-trading"
echo "  3. Complete Robinhood OAuth + Agentic account on desktop"
echo "  4. In Agent chat, run the analysis-only prompt from README.md"
echo
echo "Terminal cannot place trades — Robinhood MCP auth lives in Cursor."
