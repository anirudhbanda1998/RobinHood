# Robinhood Agent

A VS Code Copilot agent setup for [Robinhood Agentic Trading](https://robinhood.com/us/en/support/articles/agentic-trading-overview/) — connect an AI agent to a dedicated Robinhood brokerage account via the official Trading MCP.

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
2. [Visual Studio Code](https://code.visualstudio.com/) with GitHub Copilot Agent mode and MCP support
3. Desktop browser for Agentic account onboarding (mobile auth requires copying the URL to desktop)

## Setup

### 1. Connect Robinhood Trading MCP

This project includes `.vscode/mcp.json` preconfigured with the official endpoint:

```
https://agent.robinhood.com/mcp/trading
```

**In VS Code:**

1. Open the **MCP: List Servers** command from the Command Palette
2. Find **robinhood-trading** (from this project's `.vscode/mcp.json`)
3. Start the server and complete OAuth authentication with Robinhood

Alternatively, use the MCP server configuration UI if the project config does not appear.

### 2. Open your Agentic account

During MCP authentication, Robinhood prompts you to open an **Agentic account** — a separate self-directed investing account used exclusively for agent-placed trades.

> You can only open and authenticate an Agentic account on desktop.

### 3. Start the agent (copy-paste these)

Open this folder in VS Code with GitHub Copilot enabled and start an Agent chat.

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
- The included skill (`.github/skills/robinhood-trading/`) instructs the agent to simulate orders and ask for confirmation before placing real trades.
- Agentic trading carries significant risk. Review [Robinhood's disclosures](https://robinhood.com/us/en/support/articles/agentic-trading-overview/) before use.

## Daily advisor (saved prompts + email)

Skill: `.github/skills/robinhood-daily-advisor/`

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

VS Code does not silently open an Agent chat on a schedule by itself. Recommended:

- **Weekdays 8:30 AM:** open an Agent chat → type `start daily advisor`
- Optionally use an external scheduler or VS Code automation workflow to invoke the `robinhood-daily-advisor` skill with “run Morning brief + email if configured, analysis only”

## Project structure

```
.vscode/
  mcp.json                              # Robinhood Trading MCP config
.github/
  copilot-instructions.md               # Always-on safety defaults
  skills/
    robinhood-trading/SKILL.md          # MCP tools & order workflows
    robinhood-momentum-strategy/SKILL.md # Earnings + sentiment strategy
    robinhood-daily-advisor/SKILL.md    # Daily/weekly prompts + email
strategy.config.json                    # Risk limits
advisor.config.json                     # Email + watchlist + schedule hints
briefs/                                 # Saved daily/weekly reports
scripts/send-brief-email.sh             # Mac Mail sender
README.md
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| MCP not connecting | Restart the server from **MCP: List Servers** and re-authenticate |
| No Agentic account prompt | Use desktop; ensure primary account is in good standing |
| Tools missing | Account/jurisdiction may limit available tools; rediscover or re-authenticate |
| Agent places trades without asking | Reinstruct: "Always simulate and confirm before placing orders" |

## Official resources

- [Agentic Trading overview](https://robinhood.com/us/en/support/articles/agentic-trading-overview/)
- [Trading with your agent (tool reference)](https://robinhood.com/us/en/support/articles/trading-with-your-agent/)
- [Robinhood Agentic Trading product page](https://robinhood.com/us/en/support/articles/agentic-trading-overview/)
