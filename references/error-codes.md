# Polymarket CLOB API Error Codes

## HTTP-Level Errors

| Status | Error | Cause | Fix |
|--------|-------|-------|-----|
| 401 | `Unauthorized/Invalid api key` | API key missing, expired, or invalid | Verify all 5 POLY_* headers. Re-derive API creds if needed. |
| 401 | `Invalid L1 Request headers` | L1 HMAC signature malformed or doesn't match | Check EIP-712 signing. Verify private key matches expected address. |
| 400 | `not enough balance / allowance` | Insufficient USDC.e or token allowance | Check balance. For EOA wallets, set token allowances on the Exchange contract. |
| 400 | `Trading is currently disabled` | Exchange is paused | Wait. Check polymarket.com for status updates. |
| 400 | `Trading is currently cancel-only` | Exchange in cancel-only mode | Only cancels accepted. Cannot place new orders. |
| 429 | `Too Many Requests` | Rate limit exceeded | Implement exponential backoff. See rate-limits.md. |

## Orderbook Endpoint Errors

| Error | Cause | Fix |
|-------|-------|-----|
| `Invalid token id` | `token_id` param missing or invalid | Verify token_id from Gamma API. It's the token ID, not the condition_id. |

## Order Validation Errors (returned in POST /order response body)

| Error | Cause | Fix |
|-------|-------|-----|
| `the order owner has to be the owner of the API KEY` | Maker address doesn't match API key owner | Ensure the signing wallet matches the one that created the API credentials. |
| `Too many orders in payload: {N}, max allowed: {M}` | Batch exceeds max (15 for POST /orders, 3000 for DELETE /orders) | Split into smaller batches. |

## Order Processing Errors (200 response, but order failed)

These appear in the response body when an order passes initial validation but fails during processing:

| Error | Cause | Fix |
|-------|-------|-----|
| `invalid post-only order: order crosses book` | Post-only order would immediately match | Adjust price so it rests on the book (below best ask for BUY, above best bid for SELL). |
| `order {id} is invalid. Price ({price}) breaks minimum tick size rule: {tick}` | Price not aligned with tick size | Use `GET /tick-size?token_id=...` to get valid increment. Round price accordingly. |

## Order Response Status Field

When placing an order, the response includes a `status` field:

| Status | Meaning |
|--------|---------|
| `matched` | Order was immediately filled (fully or partially) |
| `delayed` | Order is being processed (check back later) |
| `live` | Order is resting on the book |

If `success` is `false`, check `errorMsg` for the specific failure reason.

## Debugging Steps

1. **401 errors**: Most common cause is wrong `signature_type`. If you have a Polymarket.com account, you need type 1 or 2, not 0. Also verify the `funder` address matches your proxy wallet.

2. **400 balance errors**: For proxy wallets, the balance must be in the proxy address, not the signing key's EOA address. The `funder` parameter tells the CLOB where to look for funds.

3. **Tick size errors**: Different markets can have different tick sizes (0.01, 0.001, etc.). Always query before placing orders.

4. **Post-only rejections**: This is by design — post-only orders protect you from unexpected fills. If you want to cross the spread, don't use `postOnly=true`.

5. **Stale nonce**: If placing orders concurrently from the same account, nonce conflicts can occur. Serialize order placement or implement nonce management.
