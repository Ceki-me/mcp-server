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
| Skill `ceki` | `skills/ceki/SKILL.md` | Overview: MCP auth, browser rental via MCP, hiring, jobs, billing |
| Skill `real-browser-ceki` | `skills/real-browser-ceki/SKILL.md` | Full `ceki` CLI/SDK guide for driving real Chrome sessions — rent flow, human-like behaviour playbook, CAPTCHA pre-warm, screenshots, profiles (`profiles/`, `examples/`) |
| Skill `real-browser-qa-ceki` | `skills/real-browser-qa-ceki/SKILL.md` | The same session toolkit framed for QA and security testing, with `profiles/` and `examples/` |
| Skill `ceki-mcp-hire` | `skills/ceki-mcp-hire/SKILL.md` | Hire a specialist end-to-end through the Ceki MCP server |
| Skill `issues-ceki` | `skills/issues-ceki/SKILL.md` | Ceki contract tasks as an agent work queue: create, take, report, timelog, vote, hand off (installer in `scripts/install.sh`) |

All five skills are picked up automatically: Cursor discovers every `skills/<name>/SKILL.md` inside the installed plugin and activates a skill by its `description`.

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
