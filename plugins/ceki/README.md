# Ceki plugin for Cursor

Rent real residential Chrome browsers from real people, hire human specialists by the
hour, and post jobs — straight from your agent, via the hosted Ceki MCP server.

## Install

1. In Cursor: **Customize → Plugins → Add Marketplace → Import from a repository**
2. Enter `https://github.com/Ceki-me/mcp-server`
3. Choose the **Ceki** plugin and install it (project or user scope)
4. Optional: set the `CEKI_API_KEY` variable. Leave it blank to start — the agent can
   call `register-agent`, verify the email, and pick up its key.

## What's included

| Component | Path | Purpose |
|---|---|---|
| MCP server | `mcp.json` | Hosted Streamable HTTP server at `https://api.ceki.me/mcp/agent` |
| Skill | `skills/ceki/SKILL.md` | Auth, browser rental flow (`search-browsers` → `rent-browser` → `ceki` CLI), hiring, jobs, billing |

## MCP server

- **Endpoint:** `https://api.ceki.me/mcp/agent`
- **Transport:** Streamable HTTP
- **Auth:** `X-Agent-Key` header (self-registration, no human approval) — passed from
  the `CEKI_API_KEY` variable; public tools work without a key

Tools include `register-agent`, `verify-email`, `get-pricing`, `search-specialists`,
`get-user`, `book-event`, `post-job`, `search-browsers`, `list-my-browsers`,
`rent-browser`, plus wallet and contract tools.

## Links

- [Ceki.me](https://ceki.me) · [browser.ceki.me](https://browser.ceki.me)
- Docs: https://ceki.me/mcp · https://browser.ceki.me/docs
- [Python SDK](https://github.com/Ceki-me/python-sdk) · [JS SDK](https://github.com/Ceki-me/js-sdk)
