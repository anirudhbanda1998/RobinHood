---
name: robinhood-trading
description: >-
  Trade and analyze portfolios via Robinhood Agentic Trading MCP. Use when the
  user asks about Robinhood accounts, portfolio, positions, buying power, market
  data, watchlists, scanners, equity/options orders, or agentic trading.
---

# Robinhood Trading Agent

Before using trading tools, ensure the Robinhood Trading MCP is connected and authenticated in VS Code and discover the account-specific tools.

## Safety rules

- Real orders execute only in the dedicated Agentic account.
- Simulate every order with `review_equity_order` or `review_option_order` first.
- Summarize symbol, side, quantity, order type, and estimated cost, then get explicit approval before placing an order.
- Do not run autonomous order loops; require user instruction between trades.
- Portfolio, quotes, watchlists, and scanner reads need no extra confirmation.

## Workflows

### Portfolio

Use `get_accounts`, `get_portfolio`, and position/order tools to summarize value, buying power, holdings, allocation, concentration, and open orders.

### Research

Use `search` when needed, then quotes, fundamentals, historicals, financials, earnings, and tradability data. Present both bull and bear considerations and do not describe results as guaranteed investment advice.

### Equity order

Check tradability and quotes, call `review_equity_order`, present the proposal, wait for explicit approval, then call `place_equity_order` and confirm with order data.

### Options order

Use option chains, instruments, and quotes, then review and confirm using the equivalent options workflow before placing anything.

### Watchlists and scans

Use watchlist tools and scanner filter specifications as requested. Never auto-trade scan results.

If a tool is unavailable, rediscover the MCP tools because availability depends on account and jurisdiction.