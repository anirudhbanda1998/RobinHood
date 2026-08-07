# Robinhood Agent

A Cursor agent setup for [Robinhood Agentic Trading](https://robinhood.com/us/en/support/articles/agentic-trading-overview/) — connect an AI agent to a dedicated Robinhood brokerage account via the official Trading MCP.

## New here? Start in 3 phases

**Important:** No bot guarantees profit. Medium-high risk means you can lose money quickly. This setup helps you *research and execute with guardrails*, not get rich automatically.

| Phase | What you do | Risk |
|-------|-------------|------|
| **1. Connect** | Link Robinhood MCP + open Agentic account | None |
| **2. Analysis only** | Agent scans market, earnings, sentiment — proposes ideas, no trades | None |
| **3. Go live** | You say "approve" on a specific trade; agent simulates then places | Real money |

Stay in Phase 2 until you're comfortable reading the agent's trade proposals.

## Your strategy (medium-high risk)

This project includes a **momentum + earnings + sentiment** workflow:

- **Market data & earnings** → Robinhood MCP (`get_earnings_calendar`, fundamentals, technicals, scanners)
- **Sentiment** → web search for recent news (Robinhood doesn't provide sentiment scores)
- **Risk limits** → `strategy.config.json` (15% max per stock, 5 positions, 8% stop / 20% target)

Edit `strategy.config.json` to change how much capital the agent should consider and how aggressive sizing is.

## What this gives you

- **Portfolio analysis** — value, positions, P&L, buying power
- **Market research** — quotes, fundamentals, earnings, technicals, scanners
- **Trading** — equity and options orders (long only today) in your Agentic account
- **Watchlists** — create, update, and manage lists

## Prerequisites

1. A Robinhood account in good standing (primary individual investing account)
2. [Cursor](https://cursor.com) with MCP support (v0.48+ for Streamable HTTP)
3. Desktop browser for Agentic account onboarding (mobile auth requires copying the URL to desktop)

## Setup

### 1. Connect Robinhood Trading MCP

This project includes `.cursor/mcp.json` preconfigured with the official endpoint:

```
https://agent.robinhood.com/mcp/trading
```

**In Cursor:**

1. Open **Settings → Cursor Settings → Tools & MCPs**
2. Find **robinhood-trading** (from this project's `.cursor/mcp.json`)
3. Click **Connect** and complete OAuth authentication with Robinhood

Alternatively, add the URL manually via **Tools & MCPs → Connect** if the project config doesn't appear.

### 2. Open your Agentic account

During MCP authentication, Robinhood prompts you to open an **Agentic account** — a separate self-directed investing account used exclusively for agent-placed trades.

> You can only open and authenticate an Agentic account on desktop.

### 3. Start the agent (copy-paste these)

Open this folder in Cursor and start an Agent chat.

**Phase 2 — analysis only (start here):**

```
Run the daily momentum + earnings + sentiment pipeline from strategy.config.json.
Analysis only — do not place any trades. Propose your top 3 ideas with scores.
```

```
Check earnings reporting in the next 7 days. Deep-dive the biggest names.
Score each for a medium-high risk momentum trade. Watchlist only.
```

```
Review my Agentic portfolio against strategy.config.json limits.
Flag anything over 15% of the account or missing a stop-loss plan.
```

**Phase 3 — when you're ready to trade (one stock at a time):**

```
Simulate a buy of [TICKER] using strategy.config.json position sizing.
Show me the full proposal with earnings, sentiment, and simulation result.
Wait for my approval before placing anything.
```

```
I approve buying [TICKER] at the proposed size. Simulate first, then place the order.
```

## Safety

- **You are responsible for all trades** your agent places.
- Orders execute only in your **Agentic account**, not your primary Robinhood account.
- The included skill (`.cursor/skills/robinhood-trading/`) instructs the agent to simulate orders and ask for confirmation before placing real trades.
- Agentic trading carries significant risk. Review [Robinhood's disclosures](https://robinhood.com/us/en/support/articles/agentic-trading-overview/) before use.

## Daily advisor (saved prompts + email)

Skill: `.cursor/skills/robinhood-daily-advisor/`

### Chat triggers (type these)

| Type this | What runs |
|-----------|-----------|
| `start daily advisor` | Morning portfolio + earnings + macro brief |
| `weekly plan` | Week-ahead risk map (CPI, earnings, cash plan) |
| `fill check` | Order fill status + stop/target plan |
| `email me the brief` | Same brief + send after it is written |

### Email setup (required once)

1. Edit `advisor.config.json` and set your real address:

```json
"email": {
  "enabled": true,
  "to": "you@yourdomain.com"
}
```

2. Open **Mail.app** on this Mac and sign in to an account that can send.
3. Briefs are saved under `briefs/YYYY-MM-DD-morning.md` (or `-weekly.md`).
4. The agent runs `./scripts/send-brief-email.sh` after each brief when email is configured.

### Schedule (automation)

Cursor cannot silently email you without either (a) an Automation / chat at that time, or (b) a remider you open. Recommended:

- **Weekdays 8:30 AM:** open Agent chat → type `start daily advisor`
- Optionally create a **Cursor Automation** on a weekday schedule whose prompt names the `robinhood-daily-advisor` skill and says “run Morning brief + email if configured, analysis only”

## Project structure

```
.cursor/
  mcp.json                              # Robinhood Trading MCP config
  rules/robinhood-agent.mdc             # Always-on safety defaults
  skills/
    robinhood-trading/SKILL.md          # MCP tools & order workflows
    robinhood-momentum-strategy/SKILL.md # Earnings + sentiment strategy
    robinhood-daily-advisor/SKILL.md  # Daily/weekly prompts + email
strategy.config.json                    # Risk limits
advisor.config.json                     # Email + watchlist + schedule hints
briefs/                                 # Saved daily/weekly reports
scripts/send-brief-email.sh             # Mac Mail sender
README.md
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| MCP not connecting | Disconnect and reconnect in Tools & MCPs |
| No Agentic account prompt | Use desktop; ensure primary account is in good standing |
| Tools missing | Account/jurisdiction may limit available tools; re-authenticate |
| Agent places trades without asking | Reinstruct: "Always simulate and confirm before placing orders" |

## Official resources

- [Agentic Trading overview](https://robinhood.com/us/en/support/articles/agentic-trading-overview/)
- [Trading with your agent (tool reference)](https://robinhood.com/us/en/support/articles/trading-with-your-agent/)
- [Robinhood Agentic Trading product page](https://robinhood.com/us/en/support/articles/agentic-trading-overview/)
