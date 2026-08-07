---
name: robinhood-momentum-strategy
description: >-
  Medium-to-high-risk market analysis using Robinhood MCP for market data,
  earnings, and technicals plus web research for sentiment. Use for trade ideas,
  screening, earnings plays, momentum trades, and pre-trade analysis.
---

# Momentum + Earnings + Sentiment Strategy

Read `strategy.config.json` before every analysis or trade proposal. Explain decisions plainly and begin in analysis-only mode until the user says `go live` or approves a specific trade.

## Pipeline

1. Read the strategy config and establish the Agentic portfolio baseline.
2. Check the next 7–14 days of earnings and flag current holdings.
3. Screen for above-average volume, price above the 20-day moving average, and momentum with RSI around 50–70 when the available tools support those filters.
4. Deep-dive the top 3–5 candidates using quotes, historicals, fundamentals, financials, earnings, technical indicators, tradability, and recent web news.
5. Score each candidate using the configured earnings, technical, fundamentals, and sentiment weights.
6. Propose only candidates meeting `min_score_to_propose_trade`; keep others on a watchlist.

## Risk rules

Apply the configured maximum position size, open-position limit, cash reserve, stop-loss, take-profit, and daily trade limit. Avoid entries on earnings day when configured and prefer post-earnings drift. Check current positions before proposing a new trade.

Sentiment is qualitative web research, not a Robinhood-provided score. Never promise profit. Every proposal must include earnings context, sentiment, score rationale, position size, stop/target, and an order simulation. Follow the Robinhood trading skill before placing anything.