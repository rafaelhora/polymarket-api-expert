# Polymarket API Architecture Reference

## Table of Contents
1. [API Overview](#api-overview)
2. [Gamma API](#gamma-api)
3. [CLOB API](#clob-api)
4. [Data API](#data-api)
5. [Bridge API](#bridge-api)
6. [WebSocket Endpoints](#websocket-endpoints)
7. [Subgraph](#subgraph)
8. [Conditional Token Framework](#ctf)
9. [Negative Risk Markets](#negative-risk)

---

## API Overview

Polymarket's backend is split into specialized APIs, each handling a different domain:

| API | Base URL | Purpose | Auth |
|-----|----------|---------|------|
| Gamma | `https://gamma-api.polymarket.com` | Market discovery, events, metadata | None |
| CLOB | `https://clob.polymarket.com` | Trading, orderbook, prices | Mixed |
| Data | `https://data-api.polymarket.com` | User positions, trades, analytics | None |
| Bridge | `https://bridge.polymarket.com` | Deposits/withdrawals (proxy of fun.xyz) | Varies |

**Why the split matters**: The Gamma API handles heavy read traffic (market browsing) and can be cached aggressively. The CLOB API handles state-changing operations (orders) and needs tight security/rate limits. The Data API isolates personal data queries. This separation lets each service scale independently.

---

## Gamma API

**Base URL**: `https://gamma-api.polymarket.com`
**Auth**: None required

The Gamma API is the primary API for discovering and browsing market data. It indexes both on-chain and off-chain data into a developer-friendly REST format.

### Key Endpoints

**Events**
- `GET /events` — List events (paginated). Supports filters: `tag`, `slug`, `status`, `text` search
- `GET /events/{id}` — Get event by ID
- `GET /events/slug/{slug}` — Get event by slug

**Markets**
- `GET /markets` — List markets. Supports filters, sorting, pagination
- `GET /markets/{id}` — Get market by condition ID
- `GET /markets/slug/{slug}` — Get market by slug
- `GET /markets/{id}/tags` — Get tags for a market
- `GET /sampling-markets` — Lightweight market list for sampling
- `GET /simplified-markets` — Simplified market objects (less data)

**Tags**
- `GET /tags` — List all tags
- `GET /tags/{id}` — Get tag by ID
- `GET /tags/slug/{slug}` — Get tag by slug
- `GET /tags/{id}/related` — Related tags

**Series**
- `GET /series` — List series
- `GET /series/{id}` — Get series by ID

**Other**
- `GET /comments` — List comments
- `GET /profiles/{address}` — Public profile by wallet address
- `GET /search` — Search markets, events, and profiles
- `GET /sports/metadata` — Sports metadata
- `GET /sports/types` — Valid sports market types
- `GET /sports/teams` — List teams

### Gamma Data Structure

An **Event** contains one or more **Markets**. Each **Market** has:
- `condition_id` — The unique market identifier
- `tokens` — Array of token objects, each with:
  - `token_id` — Unique token identifier (this is what you use for CLOB operations)
  - `outcome` — "Yes" or "No"
  - `price` — Current price (0 to 1)
- `question` — The market question
- `slug` — URL-friendly identifier
- `active` — Whether the market is active
- `closed` — Whether the market is closed
- `neg_risk` — Whether this is a negative risk market (important for order signing)

---

## CLOB API

**Base URL**: `https://clob.polymarket.com`
**Auth**: Public endpoints: None. Trading endpoints: L2 headers (5 POLY_* headers)

### Public Endpoints (No Auth)

**Market Data**
- `GET /book` — Order book for a single token. Params: `token_id`
- `POST /books` — Order books for multiple tokens. Body: `[{token_id}]`
- `GET /price` — Best price for a token+side. Params: `token_id`, `side` (BUY/SELL)
- `POST /prices` — Prices for multiple token+side pairs
- `GET /midpoint` — Midpoint price (avg of best bid and ask). Params: `token_id`
- `POST /midpoints` — Midpoints for multiple tokens
- `GET /spread` — Spread (best ask - best bid). Params: `token_id`
- `POST /spreads` — Spreads for multiple tokens
- `GET /last-trade-price` — Last trade price. Params: `token_id`
- `POST /last-trade-prices` — Last trade prices for multiple tokens
- `GET /tick-size` — Minimum price increment. Params: `token_id`
- `GET /fee-rate` — Base fee rate. Params: `token_id`
- `GET /prices-history` — Historical price data. Params: `token_id`, `startTs`, `endTs`, `fidelity`

**System**
- `GET /time` — Server timestamp (for clock sync)
- `GET /` — Health check

### Authenticated Endpoints (L2 Headers)

**Order Management**
- `POST /order` — Place a single order
- `POST /orders` — Place multiple orders (max 15 per request)
- `GET /order/{id}` — Get order by ID
- `GET /orders` — Get user's open orders (paginated)
- `DELETE /order/{id}` — Cancel single order
- `DELETE /orders` — Cancel multiple orders (max 3000 per request)
- `DELETE /cancel-all` — Cancel all orders
- `DELETE /cancel-market-orders` — Cancel orders for a specific market+asset

**Trades**
- `GET /trades` — Get user's trades (paginated)

**Session**
- `POST /heartbeat` — Keep session alive (prevents auto-cancel of all orders)

**Auth**
- `GET /api-key` — Get or derive API key
- `POST /api-key` — Create API key
- `DELETE /api-key` — Delete API key

### Order Object Structure

```json
{
  "order": {
    "tokenID": "string",
    "price": "string",  // "0.65"
    "size": "string",   // "100"
    "side": "BUY" | "SELL",
    "feeRateBps": "string",
    "nonce": "string",
    "expiration": "string",
    "signature": "string",
    "maker": "string",
    "taker": "string",
    "signatureType": 0 | 1 | 2
  },
  "orderType": "GTC" | "GTD" | "FOK" | "FAK",
  "postOnly": false
}
```

**Order Types:**
- **GTC** (Good Till Cancel): Rests on book until filled or canceled
- **GTD** (Good Till Date): Like GTC but with expiration timestamp
- **FOK** (Fill or Kill): Must fill entirely and immediately, or reject. Market order behavior.
- **FAK** (Fill and Kill): Fill what's available immediately, cancel the rest. Market order behavior.

---

## Data API

**Base URL**: `https://data-api.polymarket.com`
**Auth**: None required

### Key Endpoints

**Positions**
- `GET /positions` — Current positions for a user. Params: `user`, `market` (optional)
- `GET /closed-positions` — Closed positions for a user
- `GET /positions/market` — Positions for a specific market
- `GET /top-holders` — Top holders for markets

**Trades**
- `GET /trades` — Trades for a user or markets

**Activity & Analytics**
- `GET /activity` — User activity feed
- `GET /value` — Total value of user's positions
- `GET /total-markets-traded` — Count of markets a user has traded
- `GET /leaderboard` — Trader leaderboard rankings
- `GET /open-interest` — Open interest for markets
- `GET /live-volume` — Live volume for events

**Builder Analytics**
- `GET /builder-leaderboard` — Aggregated builder leaderboard
- `GET /builder-volume-timeseries` — Daily builder volume

**Rewards**
- `GET /rewards/configurations` — Active reward configurations
- `GET /rewards/earnings` — User earnings by date
- `GET /rewards/markets` — Markets with reward configs
- `GET /rewards/percentages` — Real-time reward percentages per user

---

## Bridge API

**Base URL**: `https://bridge.polymarket.com`
**Note**: This is a proxy of the fun.xyz service, not built by Polymarket.

- `POST /deposit-addresses` — Create deposit addresses
- `POST /withdrawal-addresses` — Create withdrawal addresses
- `GET /quote` — Get deposit/withdrawal quote
- `GET /supported-assets` — Supported chains and tokens
- `GET /transaction/{id}` — Transaction status

---

## WebSocket Endpoints

**Main WSS**: `wss://ws-subscriptions-clob.polymarket.com/ws`

### Market Channel (Public)
Subscribe to real-time orderbook updates, price changes, and market lifecycle events.
```json
{
  "type": "subscribe",
  "channel": "market",
  "assets_id": "<token_id>"
}
```

### User Channel (Authenticated)
Subscribe to order status updates and trade notifications for your account.
Requires authentication headers in the subscription message.

### Sports Channel (Public)
Real-time sports match results and game state.

### RTDS (Real-Time Data Stream)
- Crypto prices stream
- Comments stream
- Optimized for market makers needing low-latency data

---

## Conditional Token Framework (CTF)

Polymarket uses Gnosis's Conditional Token Framework on Polygon:

- **Split**: Convert USDC.e → YES + NO tokens for a market
- **Merge**: Convert YES + NO tokens → USDC.e (reverse of split)
- **Redeem**: After market resolution, exchange winning tokens → USDC.e

Contract addresses are listed at `https://docs.polymarket.com/resources/contract-addresses`

---

## Negative Risk Markets

Multi-outcome events (e.g., "Who will win the election?" with 5+ candidates) use negative risk:
- Capital-efficient: You don't need to buy all other outcomes to short one
- The `neg_risk` flag on a market indicates this
- Order signing is different — pass `negRisk: true` in order options
- Always check this flag before placing orders, as incorrect handling will cause failures
