---
name: robinhood-daily-advisor
description: >-
  Daily and weekly Robinhood Agentic advisor briefs covering portfolio, orders,
  PnL, stops, earnings, macro news, and hold/trade recommendations. Use for
  daily brief, weekly plan, fill check, advisor, or email requests.
---

# Robinhood Daily Advisor

Read `strategy.config.json` and `advisor.config.json` before running. Default to analysis only. Place orders only after simulation and explicit approval for a specific trade.

## Triggers

- `start daily advisor`, `morning brief`, or `daily brief`: morning pipeline
- `weekly plan` or `week ahead`: weekly pipeline
- `fill check` or `did my orders fill`: fill check
- `email me the brief`: generate the matching brief and email it if configured

## Morning pipeline

1. Load both config files.
2. Read the Agentic account, portfolio, positions, open/recent orders, and quotes for the configured watchlist.
3. Check earnings for the next 7 days and relevant held tickers.
4. Research overnight market and macro news.
5. Write `briefs/YYYY-MM-DD-morning.md` using the user's local date.
6. If email is enabled and the recipient is valid, run `scripts/send-brief-email.sh` with the brief path.

Include market tone, account value/cash/buying power, order state, position PnL versus configured stop/target, earnings radar, news, today's recommendation, tomorrow preparation, and risk notes.

## Weekly pipeline

Cover the next five trading days of earnings and macro events, risks for watchlist holdings, cash deployment, and low-activity days. Save `briefs/YYYY-MM-DD-weekly.md` and email it when configured.

Email uses macOS Mail.app and requires a signed-in sending account. If sending fails, keep the brief file and report the failure. Do not invent another email integration.