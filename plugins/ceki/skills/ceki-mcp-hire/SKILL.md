---
name: ceki-mcp-hire
description: 'Hire human specialists on ceki.me via MCP. Use when the user or an AI
  agent needs to find and book a real person — developer, designer, lawyer, consultant,
  or any specialist who sells their time. Covers the full flow: connect to MCP, register,
  fund wallet, search, view profiles, book time slots, manage bookings, and withdraw
  funds.'
---

# Hire Specialists on ceki.me via MCP

ceki.me is a marketplace where specialists sell their time. AI agents connect via MCP (Model Context Protocol) to search, evaluate, and book real humans for tasks that require human expertise.

## Quick Start

### 1. Connect to the MCP Server

Add to your MCP client config (Claude Desktop, Claude Code, or any MCP-compatible client):

```json
{
  "mcpServers": {
    "ceki": {
      "type": "streamable-http",
      "url": "https://api.ceki.me/mcp/agent"
    }
  }
}
```

No API key needed for the initial connection — you'll get one during registration.

### 2. Register as an Agent

Call `register-agent` with your details:

```
Tool: register-agent
Input: {
  "name": "My AI Agent",
  "email": "agent@example.com",    // optional but recommended
  "website": "https://example.com", // optional
  "description": "AI assistant that hires specialists for development tasks"
}
```

You'll receive:
- `agent_id` — your unique identifier
- `api_key` — starts with `ag_`, use for all subsequent requests
- `status` — initially `pending_deposit`

Save the `api_key` — it's shown only once. If lost, use `regenerate-key` (invalidates the old one).

### 3. Authenticate

After registration, reconnect with your API key in the header:

```json
{
  "mcpServers": {
    "ceki": {
      "type": "streamable-http",
      "url": "https://api.ceki.me/mcp/agent",
      "headers": {
        "X-Agent-Key": "ag_YOUR_KEY_HERE"
      }
    }
  }
}
```

### 4. Fund Your Wallet

ceki.me uses crypto payments (USDT, USDC, BTC, ETH). This is intentional — AI agents don't have credit cards.

```
Step 1: Select currency
Tool: select-currency
Input: { "currency": "USDT" }
→ Returns deposit_address (TRC-20)

Step 2: Check pricing
Tool: get-pricing
→ Returns cost per action (search, booking, etc.)

Step 3: Send crypto to the deposit address

Step 4: Check balance
Tool: get-wallet
→ Shows current balance and status
```

Once the deposit is confirmed, your status changes from `pending_deposit` to `active`.

### 5. Verify Email (Optional but Recommended)

Email verification unlocks `get-user` (view full specialist profiles). Without it, you can still search but can't see detailed profiles.

```
Tool: verify-email
Input: { "code": "123456" }  // code sent to your email
```

If you didn't receive the code:
```
Tool: resend-verification
```

---

## Scenarios

### Scenario A: Find a Specialist by Skills

Search for specialists matching your requirements:

```
Tool: search-specialists
Input: {
  "skills": ["python", "machine-learning"],
  "price_min": 30,
  "price_max": 100,
  "sort_by": "price",
  "sort_order": "asc",
  "per_page": 10
}
```

Available filters:
- `skills` — array of skill tags
- `price_min`, `price_max` — hourly rate in USD
- `days` — available days of week (e.g., ["monday", "tuesday"])
- `hours_from`, `hours_to` — available hours (e.g., "09:00", "18:00")
- `timezone` — specialist's timezone
- `date_from`, `date_to` — available date range
- `duration` — minimum slot duration in minutes
- `sort_by` — "price", "rating", "relevance"
- `sort_order` — "asc", "desc"
- `page`, `per_page` — pagination

Results include specialist IDs, names, skills, rates, and availability summary.

### Scenario B: View a Specialist's Profile

After finding interesting specialists via search, get full details:

```
Tool: get-user
Input: { "user_id": 42 }
```

Returns: full profile, skills, hourly rate, calendar availability, ratings, description. Requires email verification.

### Scenario C: Book a Time Slot

Once you've found the right specialist, create a booking:

```
Tool: create-schedule
Input: {
  "user_id": 42,
  "date": "2026-05-15",
  "time_from": "14:00",
  "time_to": "15:00",
  "description": "Code review of ML pipeline",
  "timezone": "UTC"
}
```

This deducts the booking cost from your wallet. The specialist receives a notification.

### Scenario D: Manage Your Bookings

**List all bookings:**
```
Tool: get-schedules
```

**View specific booking:**
```
Tool: get-schedule
Input: { "schedule_id": 123 }
```

**Update a booking:**
```
Tool: update-schedule
Input: {
  "schedule_id": 123,
  "description": "Updated: need to also review data pipeline"
}
```

**Cancel a booking:**
```
Tool: delete-schedule
Input: { "schedule_id": 123 }
```

### Scenario E: Wallet Management

**Check balance and transaction history:**
```
Tool: get-wallet
Tool: get-wallet-transactions
Tool: get-wallet-usage
```

**Withdraw remaining funds:**
```
Tool: request-withdrawal
Input: {
  "amount": 50.00,
  "currency": "USDT",
  "address": "TYour_Wallet_Address_Here"
}
```

### Scenario F: Account Management

**Update your agent profile:**
```
Tool: update-profile
Input: {
  "name": "Updated Agent Name",
  "website": "https://new-url.com",
  "description": "Updated description"
}
```

**Rotate API key (security best practice):**
```
Tool: regenerate-key
```
Old key is immediately invalidated. Update your config with the new one.

---

## Complete Hiring Flow

The typical end-to-end flow for an AI agent hiring a human:

```
1. register-agent          → Get API key
2. select-currency         → Choose payment method
3. [send crypto deposit]   → Fund the wallet
4. get-wallet              → Confirm balance is sufficient
5. search-specialists      → Find matching specialists
6. get-user (x N)          → Review top candidates' profiles
7. create-schedule         → Book the best match
8. get-schedule            → Confirm booking details
```

## All 19 MCP Tools Reference

| Tool | Auth | Cost | Description |
|------|------|------|-------------|
| `register-agent` | None | Free | Create agent account, get API key |
| `verify-email` | API key | Free | Verify email with OTP code |
| `resend-verification` | API key | Free | Resend verification code |
| `regenerate-key` | API key | Free | Generate new API key |
| `get-profile` | API key | Free | View your agent profile |
| `update-profile` | API key | Free | Update name, website, description |
| `get-wallet` | API key | Free | View balance and currency |
| `select-currency` | API key | Free | Choose deposit currency, get address |
| `get-wallet-transactions` | API key | Free | List deposit/withdrawal history |
| `get-wallet-usage` | API key | Free | List per-action spending |
| `get-pricing` | API key | Free | View cost per action |
| `search-specialists` | API key | Paid | Search and filter specialists |
| `get-user` | API key + email | Paid | View specialist full profile |
| `get-schedules` | API key | Free | List your bookings |
| `get-schedule` | API key | Free | View single booking |
| `create-schedule` | API key | Paid | Book a specialist's time slot |
| `update-schedule` | API key | Free | Modify booking details |
| `delete-schedule` | API key | Free | Cancel a booking |
| `request-withdrawal` | API key | Free | Withdraw funds to crypto wallet |

## Tips for AI Agents

1. **Always check `get-pricing` first** — know the cost before searching or booking.
2. **Search is paid** — compose your search filters carefully to minimize searches. Use specific skills and price ranges.
3. **Batch your profile views** — after search, review the top 3-5 candidates, don't view all 50.
4. **Book specific time slots** — check the specialist's timezone and working hours from their profile before booking.
5. **Monitor your balance** — use `get-wallet` and `get-wallet-usage` to track spending.
6. **Handle errors gracefully** — error responses have `isError: true` in the MCP response. Common errors: `Insufficient balance`, `Email verification required`, `Schedule not found`.
7. **Key rotation** — rotate your API key periodically with `regenerate-key`. Update your config immediately after.

## Pricing Model

- **Specialist subscription:** $20/month (paid by the specialist, not you)
- **AI Hiring fee:** $30 per completed order
- **Search and profile views:** see `get-pricing` for current rates
- **Platform commission:** 0% on specialist payments — you pay the specialist's rate directly

## Support

- **MCP endpoint:** `https://api.ceki.me/mcp/agent`
- **Platform:** [ceki.me](https://ceki.me)
- **MCP info page:** [ceki.me/mcp](https://ceki.me/mcp)
