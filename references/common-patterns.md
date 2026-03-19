# Common Polymarket Integration Patterns

Reusable code patterns for frequent tasks. Both Python and TypeScript versions provided.

## Table of Contents
1. [Fetch Active Markets](#fetch-active-markets)
2. [Get Token IDs for a Market](#get-token-ids)
3. [Read Orderbook](#read-orderbook)
4. [Place a Limit Order](#place-limit-order)
5. [Place a Market Order](#place-market-order)
6. [Cancel Orders](#cancel-orders)
7. [Monitor Positions](#monitor-positions)
8. [Historical Prices](#historical-prices)
9. [WebSocket Price Feed](#websocket-price-feed)
10. [Curl Debugging Examples](#curl-examples)

---

## Fetch Active Markets

### Python
```python
import requests

GAMMA_URL = "https://gamma-api.polymarket.com"

def fetch_active_markets(limit=100, offset=0):
    """Fetch active markets from Gamma API."""
    resp = requests.get(f"{GAMMA_URL}/markets", params={
        "limit": limit,
        "offset": offset,
        "active": True,
        "closed": False,
    })
    resp.raise_for_status()
    return resp.json()

def search_markets(query: str):
    """Search markets by text."""
    resp = requests.get(f"{GAMMA_URL}/search", params={"q": query})
    resp.raise_for_status()
    return resp.json()
```

### curl
```bash
# List active markets
curl "https://gamma-api.polymarket.com/markets?limit=10&active=true&closed=false"

# Search
curl "https://gamma-api.polymarket.com/search?q=bitcoin"
```

---

## Get Token IDs for a Market

Token IDs are essential — they're what CLOB endpoints use. You get them from the Gamma API market response.

### Python
```python
def get_token_ids(condition_id: str):
    """Get YES and NO token IDs for a market."""
    resp = requests.get(f"{GAMMA_URL}/markets/{condition_id}")
    resp.raise_for_status()
    market = resp.json()
    tokens = {}
    for token in market.get("tokens", []):
        tokens[token["outcome"]] = token["token_id"]
    return tokens  # {"Yes": "...", "No": "..."}
```

---

## Read Orderbook

### Python (SDK)
```python
from py_clob_client.client import ClobClient
from py_clob_client.clob_types import BookParams

client = ClobClient(host="https://clob.polymarket.com", chain_id=137)

# Single token
book = client.get_order_book(token_id)

# Multiple tokens (batch — more efficient)
books = client.get_order_books([
    BookParams(token_id=token_id_1),
    BookParams(token_id=token_id_2),
])
```

### Python (raw HTTP)
```python
def get_orderbook(token_id: str):
    resp = requests.get(f"https://clob.polymarket.com/book", params={"token_id": token_id})
    resp.raise_for_status()
    return resp.json()  # {"bids": [...], "asks": [...], "market": "...", "hash": "..."}
```

### curl
```bash
# Single orderbook
curl "https://clob.polymarket.com/book?token_id=YOUR_TOKEN_ID"

# Midpoint price
curl "https://clob.polymarket.com/midpoint?token_id=YOUR_TOKEN_ID"

# Best price for a side
curl "https://clob.polymarket.com/price?token_id=YOUR_TOKEN_ID&side=BUY"
```

---

## Place a Limit Order

### Python (SDK)
```python
import os
from py_clob_client.client import ClobClient
from py_clob_client.clob_types import OrderArgs, OrderType
from py_clob_client.order_builder.constants import BUY, SELL

def create_authenticated_client():
    client = ClobClient(
        host="https://clob.polymarket.com",
        key=os.getenv("POLY_PRIVATE_KEY"),
        chain_id=137,
        signature_type=1,  # Adjust for your wallet type
        funder=os.getenv("POLY_FUNDER_ADDRESS"),
    )
    client.set_api_creds(client.create_or_derive_api_creds())
    return client

def place_limit_order(client, token_id: str, price: float, size: float, side):
    """Place a GTC limit order. Returns order response."""
    # SECURITY: Validate inputs
    assert 0 < price < 1, f"Price must be between 0 and 1, got {price}"
    assert size > 0, f"Size must be positive, got {size}"
    
    # Fetch tick size and validate
    tick_info = client.get_tick_size(token_id)
    # Round price to tick size... (implementation depends on tick format)
    
    order_args = OrderArgs(
        token_id=token_id,
        price=price,
        size=size,
        side=side,
    )
    signed_order = client.create_order(order_args)
    resp = client.post_order(signed_order, OrderType.GTC)
    
    if not resp.get("success"):
        raise RuntimeError(f"Order failed: {resp.get('errorMsg', 'unknown error')}")
    
    return resp
```

---

## Place a Market Order

### Python (SDK)
```python
from py_clob_client.clob_types import MarketOrderArgs, OrderType

def place_market_order(client, token_id: str, amount: float, side):
    """Place a FOK market order. amount is in USDC for BUY, shares for SELL."""
    mo = MarketOrderArgs(
        token_id=token_id,
        amount=amount,
        side=side,
        order_type=OrderType.FOK,
    )
    signed = client.create_market_order(mo)
    resp = client.post_order(signed, OrderType.FOK)
    
    if not resp.get("success"):
        raise RuntimeError(f"Market order failed: {resp.get('errorMsg')}")
    
    return resp
```

---

## Cancel Orders

### Python (SDK)
```python
# Cancel single order
client.cancel(order_id="ORDER_ID_HERE")

# Cancel all orders
client.cancel_all()

# Cancel orders for a specific market
client.cancel_market_orders(
    market="CONDITION_ID",
    asset_id="TOKEN_ID"  
)
```

### curl
```bash
# Cancel all (requires L2 auth headers — use SDK for simplicity)
# This shows the general structure:
curl -X DELETE "https://clob.polymarket.com/cancel-all" \
  -H "POLY_ADDRESS: <address>" \
  -H "POLY_SIGNATURE: <hmac_sig>" \
  -H "POLY_TIMESTAMP: <timestamp>" \
  -H "POLY_NONCE: <nonce>" \
  -H "POLY_API_KEY: <api_key>"
```

---

## Monitor Positions

### Python (Data API)
```python
def get_positions(user_address: str):
    """Get current open positions for a user."""
    resp = requests.get(f"https://data-api.polymarket.com/positions", params={
        "user": user_address,
    })
    resp.raise_for_status()
    return resp.json()

def get_trades(user_address: str, market: str = None):
    """Get trade history."""
    params = {"user": user_address}
    if market:
        params["market"] = market
    resp = requests.get(f"https://data-api.polymarket.com/trades", params=params)
    resp.raise_for_status()
    return resp.json()
```

---

## Historical Prices

### Python
```python
def get_price_history(token_id: str, start_ts: int, end_ts: int, fidelity: int = 60):
    """
    Fetch historical prices for backtesting.
    fidelity: interval in seconds (60 = 1min, 3600 = 1hr, 86400 = 1 day)
    """
    resp = requests.get(f"https://clob.polymarket.com/prices-history", params={
        "token_id": token_id,
        "startTs": start_ts,
        "endTs": end_ts,
        "fidelity": fidelity,
    })
    resp.raise_for_status()
    return resp.json()  # {"history": [{"t": timestamp, "p": price}, ...]}
```

### curl
```bash
curl "https://clob.polymarket.com/prices-history?token_id=TOKEN_ID&startTs=1700000000&endTs=1700100000&fidelity=3600"
```

---

## WebSocket Price Feed

### Python
```python
import asyncio
import websockets
import json

async def stream_prices(token_id: str, callback):
    """Stream real-time price updates for a token."""
    uri = "wss://ws-subscriptions-clob.polymarket.com/ws"
    
    while True:  # Reconnection loop
        try:
            async with websockets.connect(uri) as ws:
                await ws.send(json.dumps({
                    "type": "subscribe",
                    "channel": "market",
                    "assets_id": token_id,
                }))
                
                async for message in ws:
                    data = json.loads(message)
                    await callback(data)
                    
        except websockets.ConnectionClosed:
            print("WebSocket disconnected, reconnecting in 5s...")
            await asyncio.sleep(5)
        except Exception as e:
            print(f"WebSocket error: {e}, reconnecting in 10s...")
            await asyncio.sleep(10)
```

---

## Curl Debugging Examples

These are useful when isolating whether a problem is in your code or the API:

```bash
# Health check
curl "https://clob.polymarket.com/"

# Server time (useful for clock sync debugging)
curl "https://clob.polymarket.com/time"

# Get market info from Gamma
curl "https://gamma-api.polymarket.com/markets/CONDITION_ID"

# Get event with all markets
curl "https://gamma-api.polymarket.com/events/EVENT_ID"

# Orderbook snapshot
curl "https://clob.polymarket.com/book?token_id=TOKEN_ID" | python -m json.tool

# Current price
curl "https://clob.polymarket.com/price?token_id=TOKEN_ID&side=BUY"

# Spread
curl "https://clob.polymarket.com/spread?token_id=TOKEN_ID"

# Tick size (critical before placing orders)
curl "https://clob.polymarket.com/tick-size?token_id=TOKEN_ID"

# Fee rate
curl "https://clob.polymarket.com/fee-rate?token_id=TOKEN_ID"

# Last trade price
curl "https://clob.polymarket.com/last-trade-price?token_id=TOKEN_ID"

# User positions (Data API)
curl "https://data-api.polymarket.com/positions?user=0xYOUR_ADDRESS"

# User trades
curl "https://data-api.polymarket.com/trades?user=0xYOUR_ADDRESS"

# Open interest
curl "https://data-api.polymarket.com/open-interest?market=CONDITION_ID"
```

### Debugging Auth Issues

```bash
# Step 1: Check if the CLOB is healthy
curl "https://clob.polymarket.com/"

# Step 2: Check server time (clock skew causes auth failures)
curl "https://clob.polymarket.com/time"

# Step 3: Try a public endpoint to verify network access
curl "https://clob.polymarket.com/book?token_id=KNOWN_VALID_TOKEN_ID"

# Step 4: If public works but auth fails, the issue is in your L2 header generation.
# Use the SDK's built-in auth rather than manual header construction.
```
