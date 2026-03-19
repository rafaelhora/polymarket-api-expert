# Polymarket WebSocket Guide

## Endpoints

| Channel | URL | Auth |
|---------|-----|------|
| Market + User | `wss://ws-subscriptions-clob.polymarket.com/ws` | Market: No, User: Yes |
| RTDS | Separate endpoint (see RTDS docs) | No |

## Connection & Subscription

Open a WebSocket connection, then send subscription messages as JSON:

### Market Channel (Public)

```json
{
  "type": "subscribe",
  "channel": "market",
  "assets_id": "<token_id>"
}
```

Receives: orderbook updates, price changes, trade notifications, market lifecycle events.

### User Channel (Authenticated)

Requires an `auth` field with L2 authentication:

```json
{
  "type": "subscribe",
  "channel": "user",
  "auth": {
    "apiKey": "<POLY_API_KEY>",
    "secret": "<POLY_SECRET>",
    "passphrase": "<POLY_PASSPHRASE>",
    "timestamp": "<current_unix_timestamp>",
    "signature": "<HMAC_SHA256_signature>"
  },
  "markets": ["<condition_id>"]
}
```

Receives: order status updates (filled, canceled, etc.), trade confirmations.

### Sports Channel

```json
{
  "type": "subscribe",
  "channel": "sports"
}
```

Receives: live sports scores and game state updates.

## Message Types

### Market Channel Events
- **book**: Full orderbook snapshot or delta update
- **price_change**: Price moved
- **trade**: A trade occurred
- **market_update**: Market lifecycle (e.g., closed, resolved)

### User Channel Events
- **order_update**: Order status changed (matched, canceled, expired)
- **trade**: Your order was filled

## Implementation Pattern (Python)

```python
import asyncio
import websockets
import json

async def subscribe_market(token_id: str):
    uri = "wss://ws-subscriptions-clob.polymarket.com/ws"
    async with websockets.connect(uri) as ws:
        sub = {
            "type": "subscribe",
            "channel": "market",
            "assets_id": token_id
        }
        await ws.send(json.dumps(sub))
        
        async for message in ws:
            data = json.loads(message)
            # Process update
            print(data)
```

## Implementation Pattern (TypeScript)

```typescript
import WebSocket from "ws";

const ws = new WebSocket("wss://ws-subscriptions-clob.polymarket.com/ws");

ws.on("open", () => {
    ws.send(JSON.stringify({
        type: "subscribe",
        channel: "market",
        assets_id: "<token_id>"
    }));
});

ws.on("message", (data) => {
    const msg = JSON.parse(data.toString());
    console.log(msg);
});
```

## Best Practices

1. **Reconnection**: Always implement automatic reconnection with exponential backoff. WSS connections can drop.
2. **Heartbeat/Ping**: Send periodic pings to keep the connection alive. Most WebSocket libraries handle this, but verify.
3. **Message ordering**: Messages may arrive out of order in rare cases. Use sequence numbers or timestamps if provided.
4. **Subscription management**: Track your subscriptions. On reconnect, re-subscribe to all channels.
5. **Prefer WSS over REST polling**: WSS has no per-message rate limit and provides lower-latency updates.

## RTDS (Real-Time Data Stream)

Separate from the main WSS, RTDS provides:
- **Crypto prices**: Low-latency price feeds
- **Comments**: Real-time comment stream

Optimized for market makers who need the fastest possible data delivery.
