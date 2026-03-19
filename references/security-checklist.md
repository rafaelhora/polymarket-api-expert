# Security Review Checklist for Polymarket Trading Code

This checklist is mandatory for any code that interacts with authenticated CLOB endpoints (order placement, cancellation, key management). The reason is straightforward: Polymarket operations involve real money (USDC.e), and a bug or leak can result in irreversible financial loss.

## Pre-Review: Scope Classification

Before reviewing, classify the code:
- **Read-only** (prices, orderbook, market data): Low risk. Standard code review.
- **Key management** (create/derive API keys): Medium risk. Secrets are generated.
- **Trading** (place/cancel orders): HIGH risk. Real money at stake.
- **Fund management** (split/merge/redeem CTF, bridge): HIGH risk. Direct fund manipulation.

## Mandatory Checks for ALL Authenticated Code

### 1. Secret Management
```
□ Private key loaded from environment variable (os.getenv / process.env)
□ API key, secret, passphrase loaded from environment variables
□ No secrets in source code, comments, or string literals
□ No secrets in log statements, print/console.log, or error messages
□ No secrets in HTTP request/response logging
□ .env file listed in .gitignore
□ No secrets in test files or fixtures
```

### 2. Input Validation
```
□ token_id validated (non-empty, correct format)
□ price validated (0 < price < 1 for binary markets)
□ size validated (> 0, reasonable upper bound)
□ side validated (BUY or SELL only)
□ signature_type matches wallet type (0=EOA, 1=email, 2=browser/safe)
□ funder address provided for proxy wallets (signature_type 1 or 2)
□ neg_risk flag checked and passed correctly for negative risk markets
□ tick_size fetched and price rounded to valid increment
```

### 3. Error Handling
```
□ HTTP errors caught (401, 400, 429, 500)
□ Order response checked: success field AND errorMsg field
□ Rate limit (429) triggers backoff, not retry-spam
□ Network errors handled gracefully (timeout, connection reset)
□ Partial failures in batch operations handled (some orders succeed, some fail)
□ Error messages sanitized before logging (no secrets leaked)
```

## Additional Checks for Trading Code

### 4. Order Safety
```
□ Confirmation prompt before placing real orders (for scripts/bots)
□ Maximum order size limit enforced (prevent fat-finger errors)
□ Maximum total exposure limit enforced
□ Price sanity check (is this price reasonable for this market?)
□ Dry-run mode available for testing without real execution
□ Cancel-on-error: if something goes wrong, cancel outstanding orders
```

### 5. Bot/Automated Trading Safety
```
□ Heartbeat implemented (CLOB auto-cancels all orders if heartbeat stops)
□ Kill switch: ability to immediately cancel all orders and stop
□ Position limits: maximum position size per market
□ Loss limits: stop trading if losses exceed threshold
□ Monitoring: alerts for unusual fills, errors, or position changes
□ Graceful shutdown: cancel all orders on process exit (SIGTERM/SIGINT handler)
□ Idempotency: duplicate order prevention (track order IDs)
```

### 6. Concurrency Safety
```
□ Nonce management for concurrent order placement
□ No race conditions between order placement and cancellation
□ Thread/async safety for shared client state
□ Order state tracking is consistent across threads/processes
```

## Review Process

1. **First pass**: Read through the code looking for hardcoded secrets and obvious security issues
2. **Second pass**: Trace the flow of sensitive data (private key → signing → headers) end to end
3. **Third pass**: Verify error handling and edge cases
4. **Fourth pass**: Check for business logic safety (order limits, kill switches)

## Red Flags (Immediate Stop)

If you see any of these, flag immediately:
- Private key in source code or config file
- API credentials committed to git
- No error handling on order placement
- Market orders with no size limit
- No way to stop an automated trading bot
- Secrets logged to console or file
- HTTP traffic not using HTTPS
- Order placement in a tight loop with no rate limiting
