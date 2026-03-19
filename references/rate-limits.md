# Polymarket API Rate Limits

All rate limits are enforced using Cloudflare's throttling system. Requests over the limit are **delayed/queued** (not dropped). Some endpoints allow short bursts above the sustained rate. Limits reset on sliding time windows.

## General
| Endpoint | Limit | Type |
|----------|-------|------|
| General | 15000 req / 10s | Throttle |
| "OK" health | 100 req / 10s | Throttle |

## Data API
| Endpoint | Limit | Type |
|----------|-------|------|
| General | 1000 req / 10s | Throttle |
| `/trades` | 200 req / 10s | Throttle |
| `/positions` | 150 req / 10s | Throttle |
| `/closed-positions` | 150 req / 10s | Throttle |

## Gamma API
| Endpoint | Limit | Type |
|----------|-------|------|
| General | 4000 req / 10s | Throttle |
| `/events` | 500 req / 10s | Throttle |
| `/markets` | 300 req / 10s | Throttle |
| `/markets` + `/events` listing | 900 req / 10s | Throttle |
| Comments | 200 req / 10s | Throttle |
| Tags | 200 req / 10s | Throttle |
| Search | 350 req / 10s | Throttle |

## CLOB API — Market Data
| Endpoint | Limit | Type |
|----------|-------|------|
| General | 9000 req / 10s | Throttle |
| `/book` | 1500 req / 10s | Throttle |
| `/books` | 500 req / 10s | Throttle |
| `/price` | 1500 req / 10s | Throttle |
| `/prices` | 500 req / 10s | Throttle |
| `/midpoint` | 1500 req / 10s | Throttle |
| `/midpoints` | 500 req / 10s | Throttle |
| Price History | 1000 req / 10s | Throttle |
| Tick Size | 200 req / 10s | Throttle |

## CLOB API — Ledger
| Endpoint | Limit | Type |
|----------|-------|------|
| `/trades` `/orders` `/notifications` `/order` | 900 req / 10s | Throttle |
| `/data/orders` | 500 req / 10s | Throttle |
| `/data/trades` | 500 req / 10s | Throttle |
| `/notifications` | 125 req / 10s | Throttle |

## CLOB API — Auth
| Endpoint | Limit | Type |
|----------|-------|------|
| API Keys | 100 req / 10s | Throttle |

## CLOB API — Trading (IMPORTANT)
| Endpoint | Limit | Type | Notes |
|----------|-------|------|-------|
| POST `/order` | 3500 req / 10s (500/s) | BURST | Short burst allowed |
| POST `/order` | 36000 req / 10min (60/s) | Sustained | Long-term rate |
| DELETE `/order` | 3000 req / 10s (300/s) | BURST | Short burst allowed |
| DELETE `/order` | 30000 req / 10min (50/s) | Sustained | Long-term rate |
| Balance Allowance GET | 200 req / 10s | Throttle | |
| Balance Allowance UPDATE | 50 req / 10s | Throttle | |

## Best Practices

1. **Use batch endpoints** (`/books`, `/prices`, `/midprices`) instead of calling single-item endpoints in a loop. Each batch call supports up to 500 token IDs.

2. **Use WebSocket** for real-time data instead of polling REST. The WSS has no per-message rate limits.

3. **Implement exponential backoff** when receiving 429 (Too Many Requests) or when responses are noticeably delayed.

4. **Cache static data**: Market metadata (condition_id, token_ids, question text) rarely changes. Fetch once, reuse.

5. **Stagger bulk operations**: When placing many orders, spread them over time rather than bursting all at once.

6. **Monitor response times**: Cloudflare throttling manifests as increased latency before outright rejection. If response times spike, back off proactively.
