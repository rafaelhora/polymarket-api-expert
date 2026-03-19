# polymarket-api-expert

A [Claude Code](https://claude.ai/code) agent with deep expertise in the Polymarket prediction market platform — covering the CLOB API, Gamma API, Data API, WebSocket channels, authentication, order signing, and the Conditional Token Framework.

## What it does

Once installed, Claude Code will automatically invoke this agent when you ask about:

- Placing or canceling orders on Polymarket (CLOB API)
- Fetching markets, events, or prices (Gamma / Data API)
- WebSocket subscriptions for real-time orderbook / user data
- CLOB L1/L2 authentication and `POLY_*` headers
- `py-clob-client` or `@polymarket/clob-client` SDK usage
- `token_id` / `condition_id` / negative risk markets
- Security review of trading code
- Backtesting and market analysis

## Installation

Clone this repo and run the install script from inside it, passing the path to your project:

```bash
git clone https://github.com/rafaelhora/polymarket-api-expert.git
cd polymarket-api-expert
./install.sh /path/to/your/project
```

This copies two things into your project:

```
your-project/
└── .claude/
    └── agents/
        ├── polymarket-api-expert.md          ← agent definition
        └── polymarket-api-expert/
            └── references/                   ← 7 reference files
                ├── api-architecture.md
                ├── common-patterns.md
                ├── documentation-index.txt
                ├── error-codes.md
                ├── rate-limits.md
                ├── security-checklist.md
                └── websocket-guide.md
```

> **Note:** The agent reads reference files from `.claude/agents/polymarket-api-expert/references/` at runtime, so the install path must be your project root (not the `.claude/agents/` folder itself).

### Manual install

If you prefer to copy files manually:

```bash
cp polymarket-api-expert.md your-project/.claude/agents/
mkdir -p your-project/.claude/agents/polymarket-api-expert/references
cp references/* your-project/.claude/agents/polymarket-api-expert/references/
```

## Reference files

| File | Contents |
|------|----------|
| `api-architecture.md` | Full endpoint map for Gamma, CLOB, Data, Bridge APIs |
| `rate-limits.md` | Rate limit table for all endpoints |
| `error-codes.md` | CLOB error codes and troubleshooting guide |
| `websocket-guide.md` | WSS channels, subscription format, authentication |
| `security-checklist.md` | Security review checklist for trading code |
| `common-patterns.md` | Reusable code patterns (fetch markets, place orders, cancel, etc.) |
| `documentation-index.txt` | Full Polymarket docs index with links to every endpoint page |

## License

MIT
