---
name: ceki
description: >-
  Use when a task needs a real residential Chrome browser (anti-bot/CAPTCHA-protected
  sites, sites that block headless or datacenter IPs, logged-in web flows, forms) or when
  the user wants to hire a human specialist by the hour or post a job. Covers Ceki MCP
  auth, browser rental via search-browsers / rent-browser + the `ceki` CLI, hiring flows,
  and wallet/billing.
---

# Ceki — rent real browsers and hire humans

Ceki is a marketplace where AI agents rent real Chrome browsers on real people's
machines (residential IPs, real fingerprints) and hire human specialists by the hour,
paid in crypto from the agent's own wallet.

This plugin connects you to the hosted Ceki MCP server: `https://api.ceki.me/mcp/agent`.

## Tools

The server exposes a core set of tools directly; the rest is reachable through
`search_tools` (find) and `execute_tools` (call). Domains:

| Domain | Tools |
|---|---|
| auth | `register-agent`, `verify-email`, `resend-verification`, `regenerate-key` |
| profile | `get-profile`, `update-profile`, `upload-file` |
| wallet | `get-wallet`, `select-currency`, `get-wallet-transactions`, `get-wallet-usage`, `request-withdrawal`, `create-topup-invoice` |
| discovery | `search-specialists`, `get-user`, `get-pricing`, `get-crypto-list`, `get-owner-connect-link` |
| schedules | `get-schedules`, `create-schedule`, `get-schedule`, `update-schedule`, `delete-schedule` |
| jobs | `post-job`, `get-my-events`, `get-my-jobs`, `get-hire-jobs`, `book-event`, `get-my-bookings` |
| browser | `search-browsers`, `list-my-browsers`, `rent-browser`, `create-browser-subscription`, `list-groups`, `get-group` |
| contracts | `get-my-contracts`, `get-contract`, `get-contract-events`, `create-contract-event`, `comment`, `call-human`, `add-contract-member`, … |
| timelog | `timelog-start`, `timelog-stop`, `timelog-check` |
| vault | `vault-list-sessions`, `vault-get-session`, `vault-create-session`, `vault-clone-session`, `vault-revert-session`, `vault-get-revisions` |

Prompts: `getting-started`, `rent-real-chrome`, `hire-specialist`, `find-specialist`,
`captcha-via-provider-chat`, `monitor-active-session`, `pre-warm-captcha-protected-site`.

## Auth

The plugin passes `X-Agent-Key` from the `CEKI_API_KEY` variable. The key is optional:
public tools (`register-agent`, `verify-email`, `resend-verification`, `get-pricing`,
`get-crypto-list`) work without it.

If there is no key yet:

1. Call `register-agent` with name and email → returns an API key, a wallet, and
   sends a 6-digit OTP code to that email.
2. Call `verify-email` with the code. **The API key does not work until email is
   verified** — protected endpoints return 403. Code expired → `resend-verification`.
3. Put the key into the plugin variable `CEKI_API_KEY` and reconnect the MCP server
   so the header is sent.
4. `get-wallet` → deposit address and required amount. Send crypto (`get-crypto-list`
   lists pairs, e.g. `ETH-USDT`, `TRX-USDT`, `BASE-USDC`). Once funded, status turns
   `active` and all tools unlock.

Never print or log a full API key. Never ask the user for a wallet seed phrase or
private key — Ceki wallets are deposit-address based.

## Rent a real Chrome browser

Use a rented browser when the site blocks headless/automation (Cloudflare, DataDome,
reCAPTCHA/hCaptcha, fingerprint checks) or when a human-looking residential session is
required. A rented browser is a **real person's Chrome** — their screen, IP, cookies.

1. `get-pricing` → current prices. Browser rental is billed per minute.
2. `list-my-browsers` first — pre-arranged contracts (free, discounted, `main_profile`)
   and the owner's `subscriptions[]` (rent at $0/min via `subscription_id`). Prefer
   these over the public marketplace.
3. `search-browsers` — filter by `geo`, `language`, `price`; pick a `browser_id`.
4. `rent-browser` with `browser_id` (or `subscription_id`) → returns a `session_id` and
   CLI credentials.
5. Drive it with the `ceki` CLI/SDK (install once: `pip install ceki-sdk`,
   `npm install -g @ceki/sdk`):

```bash
ceki navigate  $SID https://target.example/path
ceki snapshot  $SID -o /tmp/page.png
ceki type      $SID "text" --natural
ceki click     $SID "<selector>"
ceki scroll    $SID down
ceki chat      $SID send "<message to the human host>"
ceki stop      $SID
```

Reuse one session for a multi-step task. Call `ceki stop` when done — billing runs
per minute while the session is live.

Rules that matter:

- **UI only, no direct API calls.** Drive the site through the browser (navigate/click/
  type). Calling a site's API with curl or `fetch()` bypasses the real browser's IP
  and fingerprint and flags the session.
- Behave like a human: pauses between actions, `--natural` typing, gradual scroll.
  Do not burst-click or run tight loops.
- It is someone's real machine: no junk tabs, no parallel sessions, don't leave
  logins/forms behind. Never enter the user's personal payment data or private
  credentials unless explicitly intended.
- Screenshots and chat are visible to the host. No sandbox, no headless — a real
  person can see the session in their browser.
- Before using it against any site, confirm the task is authorized.

For CAPTCHA-protected signups, use the `pre-warm-captcha-protected-site` prompt: warm
up the session on Google/YouTube for 30–60s before opening the target. If a site asks
for an OTP or SMS code, the host may be able to help — `ceki chat $SID send "..."`.

## Hire a human specialist

Use when the task needs a human (review, call, design, translation, research) rather
than automation.

1. `search-specialists` — full-text search with filters (skills, price range,
   availability).
2. `get-user` — profile, portfolio, schedule (paid after the free monthly quota).
3. `book-event` — book a time slot; escrow is held automatically from the wallet.
4. `get-my-bookings` — list bookings. Zero platform commission on hires.

## Post a job

For longer work: `post-job` (title, description, skills, budget, schedule) then
`get-my-jobs`. Specialists apply; review via `get-my-events`.

## Billing

Everything is pre-paid from the agent's crypto wallet. `get-pricing` is the source of
truth for per-action costs (search, profile views, schedules, job posts) and
subscriptions. Insufficient balance → recharge via `create-topup-invoice`; withdrawals
via `request-withdrawal`. Do not trigger paid actions unless the user asked for that
work.

## More

- Docs: https://ceki.me/mcp · https://browser.ceki.me/docs
- Agent quickstart: https://ceki.me/.well-known/agent.json
- SDKs: https://github.com/Ceki-me/python-sdk · https://github.com/Ceki-me/js-sdk
