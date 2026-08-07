---
name: robinhood-trading
description: >-
  Trade and analyze portfolios via Robinhood Agentic Trading MCP. Use when the
  user asks about Robinhood accounts, portfolio, positions, buying power, market
  data, watchlists, scanners, equity/options orders, or agentic trading.
---

# Robinhood Trading Agent

## Prerequisites

Before using trading tools:

1. Robinhood Trading MCP must be connected and authenticated in Cursor (Settings → Tools & MCPs).
2. User must have a Robinhood Agentic account (opens during MCP auth on desktop).
3. Call `GetMcpTools` for `robinhood-trading` before invoking tools — tool availability is account-specific.

## Safety rules (non-negotiable)

- **User owns all trades.** Remind them when placing or simulating orders.
- **Agentic account only.** Real orders execute only in the dedicated Agentic account, not other Robinhood accounts.
- **Simulate before execute.** Call `review_equity_order` or `review_option_order` before `place_*_order` unless the user explicitly skips review.
- **Confirm before placing.** Summarize symbol, side, quantity, order type, and estimated cost; get explicit approval before `place_equity_order` or `place_option_order`.
- **No autonomous loops.** Do not repeatedly place orders without user instruction between each trade.
- **Read-only is safe.** Portfolio, quotes, watchlists, and scanner tools need no extra confirmation.

## Workflow patterns

### Portfolio overview

1. `get_accounts` → identify Agentic account
2. `get_portfolio` → value, buying power, asset breakdown
3. `get_equity_positions` / `get_option_positions` → holdings
4. Summarize allocation, concentration, and buying power

### Research a ticker

1. `search` if symbol unknown
2. `get_equity_quotes` + `get_equity_fundamentals`
3. Optional: `get_equity_historicals`, `get_financials`, `get_earnings_results`
4. Present bull/bear thesis; do not treat output as investment advice

### Place an equity order

1. `get_equity_tradability` — confirm symbol is tradable
2. `get_equity_quotes` — current price context
3. `review_equity_order` — simulate and surface warnings
4. Present order summary; wait for user approval
5. `place_equity_order` only after approval
6. `get_equity_orders` to confirm status

### Place an options order

Same pattern using `get_option_chains` → `get_option_instruments` → `get_option_quotes` → `review_option_order` → confirm → `place_option_order`.

### Watchlist management

Use `get_watchlists`, `create_watchlist`, `add_to_watchlist`, `remove_from_watchlist` as requested. Confirm list name and symbols before writes.

### Market scans

1. `get_scanner_filter_specs` when building filters
2. `create_scan` or `run_scan` for saved scans
3. Present results; do not auto-trade scan hits

## Tool groups

| Group | Key tools |
|-------|-----------|
| Account | `get_accounts`, `get_portfolio`, `get_realized_pnl`, `get_pnl_trade_history` |
| Market data | `get_equity_quotes`, `get_equity_historicals`, `get_equity_fundamentals`, `get_financials`, `search` |
| Equities | `get_equity_positions`, `review_equity_order`, `place_equity_order`, `cancel_equity_order` |
| Options | `get_option_chains`, `get_option_quotes`, `review_option_order`, `place_option_order` |
| Watchlists | `get_watchlists`, `add_to_watchlist`, `create_watchlist` |
| Scanners | `get_scans`, `create_scan`, `run_scan`, `get_scanner_filter_specs` |

Tools are discovered dynamically via MCP — names above are the documented set; always verify with `GetMcpTools`.

## Output format

For portfolio analysis:

```markdown
## Portfolio snapshot
- Total value: ...
- Buying power: ...
- Top holdings: ...

## Observations
- ...

## Risks / concentration
- ...
```

For order proposals:

```markdown
## Proposed order
| Field | Value |
|-------|-------|
| Symbol | ... |
| Side | buy/sell |
| Quantity | ... |
| Order type | ... |
| Est. cost | ... |

## Simulation result
- Warnings: ...
- Proceed? (yes/no)
```

## Troubleshooting

- MCP auth errors → reconnect in Cursor Settings → Tools & MCPs
- Agentic account missing → complete onboarding during MCP auth (desktop only)
- Tool not found → re-run `GetMcpTools`; surface may differ by account/jurisdiction

## References

- [Agentic Trading overview](https://robinhood.com/us/en/support/articles/agentic-trading-overview/)
- [Trading with your agent](https://robinhood.com/us/en/support/articles/trading-with-your-agent/)
