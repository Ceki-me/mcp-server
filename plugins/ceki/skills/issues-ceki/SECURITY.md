# Security Policy

## Reporting a vulnerability

If you find a security issue in this skill (the `SKILL.md` instructions, the `install.sh` script, or the `manifest`) please report it privately.

**Do not open a public GitHub issue.**

Contact: open a private security advisory at [github.com/Ceki-me/issues-ceki-skill/security/advisories/new](https://github.com/Ceki-me/issues-ceki-skill/security/advisories/new) or email `security@ceki.me`.

Expected acknowledgment: within 3 business days.
Expected fix or status update: within 14 days for high-severity findings.

## Scope

This repository contains:

- The skill's `SKILL.md` instructions for AI agents
- The `scripts/install.sh` setup script
- The `manifest.json` ClawHub metadata

**Out of scope:**
- The `@ceki/sdk` / `ceki-sdk` CLI ([separate repo](https://github.com/Ceki-me/js-sdk) — report there)
- The Ceki backend API (closed source, report to `security@ceki.me`)
- The ClawHub registry itself (report to ClawHub security)

## What we consider a vulnerability here

- The `install.sh` transmits unexpected data, persists unexpected state, or escalates privileges beyond what's declared in `manifest.json`
- `SKILL.md` instructions lead an AI agent to violate user privacy or intended scope
- A malicious `manifest.json` entry or example config can leak the user's `CEKI_AGENT_TOKEN`
- A supply-chain risk via the `@ceki/sdk` dependency declaration

## What we don't consider in scope

- General critiques of the contract/task model, pricing, or licensing — open a discussion instead
