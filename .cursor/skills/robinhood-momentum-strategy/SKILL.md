---
name: robinhood-momentum-strategy
description: >-
  Medium-to-high-risk automated trading strategy using Robinhood MCP for market
  data, earnings, and technicals plus web research for sentiment. Use when the
  user wants trade ideas, automated screening, earnings plays, momentum trades,
  sentiment analysis, or scheduled market analysis before trading.
---

# Momentum + Earnings + Sentiment Strategy

Read `strategy.config.json` at project root before every analysis or trade proposal. User is a beginner — explain decisions in plain language.

## Honest expectations

- **No strategy guarantees profit.** Medium-high risk means larger swings — you can lose money quickly.
- **Start in analysis mode.** Until the user says "go live", produce watchlists and trade proposals only — never place orders.
- **Sentiment is external.** Robinhood MCP has no sentiment API. Use web search for recent news headlines and social/market narrative; label sentiment as qualitative, not a score from Robinhood.

## Risk profile (from config)

Apply these defaults unless `strategy.config.json` overrides:

| Rule | Default |
|------|---------|
| Max per position | 15% of Agentic account |
| Max open positions | 5 |
| Cash reserve | 20% minimum |
| Stop-loss target | 8% (tell user to set alerts; MCP may not auto-stop) |
| Take-profit target | 20% |
| Min score to propose | 7 / 10 |
| Trades per day | 3 max |

Always check current positions before proposing a new trade to avoid over-concentration.

## Daily analysis pipeline

Run this when the user asks for market analysis, trade ideas, or a daily scan:

```
Task Progress:
- [ ] 1. Portfolio baseline
- [ ] 2. Earnings calendar
- [ ] 3. Scanner / momentum screen
- [ ] 4. Deep dive top 3–5 candidates
- [ ] 5. Score and rank
- [ ] 6. Propose trades (if score ≥ threshold)
```

### Step 1 — Portfolio baseline

1. `get_accounts` → Agentic account
2. `get_portfolio` → value, buying power
3. `get_equity_positions` → what we already hold
4. Note cash reserve vs `min_cash_reserve_pct`

### Step 2 — Earnings calendar

1. `get_earnings_calendar` for next 7–14 days (large-cap filter if available)
2. Flag: reporting this week, beat/miss history matters for sentiment plays
3. Respect `avoid_earnings_day_entries` — prefer entries 1–3 days **after** report if `prefer_post_earnings_drift`

### Step 3 — Momentum screen

1. `get_scanner_filter_specs` → build or reuse a scan
2. Target filters (adjust to specs): above-average volume, price above 20-day MA, RSI 50–70 (momentum, not overbought)
3. `run_scan` or `create_scan` + run
4. Cross-reference with `get_popular_watchlists` for crowd interest

### Step 4 — Deep dive (top 3–5 tickers)

For each candidate:

| Signal | Tool / source |
|--------|----------------|
| Price & volume | `get_equity_quotes`, `get_equity_historicals` |
| Fundamentals | `get_equity_fundamentals`, `get_financials` |
| Earnings | `get_earnings_results` (estimate vs actual EPS, next report date) |
| Technicals | `get_equity_technical_indicators` (RSI, MACD, 20/50 MA) |
| Sentiment | Web search: "[TICKER] news last 7 days", "[TICKER] analyst sentiment" |
| Tradability | `get_equity_tradability` |

### Step 5 — Scoring (1–10)

Weight per `analysis_weights` in config:

| Factor | What to look for |
|--------|------------------|
| Earnings (30%) | Recent beats, rising estimates, clear report date |
| Technicals (25%) | Uptrend, RSI 50–70, MACD bullish, volume confirmation |
| Fundamentals (20%) | Reasonable valuation vs sector, revenue growth |
| Sentiment (25%) | Positive news flow, no major legal/regulatory red flags |

**Score ≥ `min_score_to_propose_trade`** → eligible for proposal. Below threshold → watchlist only.

### Step 6 — Trade proposal

For each eligible ticker:

1. Size: `min(max_single_position_pct × portfolio, buying_power × (1 - min_cash_reserve))`
2. `review_equity_order` with proposed size and order type (limit preferred for entries)
3. Output using template below
4. **Wait for explicit "approve" / "place it"** before `place_equity_order`

## Output template (beginner-friendly)

```markdown
## Today's market brief
[2–3 sentences: market tone, key earnings this week]

## Top ideas (ranked)

### 1. TICKER — Score X/10 — [BUY WATCH / PROPOSE BUY]
**Why:** ...
**Earnings:** Next report DATE; last quarter beat/miss ...
**Technicals:** RSI ..., trend ...
**Sentiment:** [summary from news search]
**Risk:** Stop ~$X (-8%), target ~$Y (+20%)
**Position size:** $Z (~N% of account)

[Repeat for #2, #3]

## Already holding
[How current positions fit the strategy]

## Not trading today because
[Tickers screened out and why]

---
**Next step:** Reply "approve TICKER" to simulate and place, or "analysis only" to keep researching.
```

## Automation modes

| Mode | User says | Agent behavior |
|------|-----------|----------------|
| Analysis only | default / "paper mode" | Scans + proposals, no orders |
| Simulated | "simulate [TICKER]" | `review_equity_order` only |
| Live | "approve [TICKER]" / "go live" | simulate → confirm → `place_equity_order` |

Never skip simulation. Never place without explicit approval unless user permanently opts out in writing in the same session (still warn once).

## Scheduled prompts (user can paste)

**Morning scan:**
> Run the daily momentum + earnings + sentiment pipeline from strategy.config.json. Analysis only — propose top 3 ideas with scores.

**Earnings week focus:**
> Check get_earnings_calendar for the next 7 days. Deep-dive the 5 largest caps reporting. Score each and flag post-earnings drift setups.

**Portfolio check:**
> Review my Agentic positions against strategy.config.json risk limits. Flag anything over 15% or missing a stop-loss plan.

## What this strategy is NOT

- Not financial advice — research assistant + execution helper only
- Not high-frequency — max 3 trades/day
- Not options-heavy by default — equities first; options only if user requests and understands risks

## References

- Config: [strategy.config.json](../../../strategy.config.json)
- Base trading skill: [robinhood-trading](../robinhood-trading/SKILL.md)
