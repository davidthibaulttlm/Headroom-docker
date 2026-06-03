# VS Code + Claude Code Extension — Headroom Proxy Setup

This guide explains how to connect the **Claude Code VS Code extension** to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- VS Code installed
- Claude Code extension installed from the VS Code Marketplace
- Logged into Claude Code (OAuth session required)

## Configuring Headroom to Use Anthropic

To use your **Claude Max/Pro subscription** (no API key needed), set `HEADROOM_BACKEND=anthropic`
in your `.env` file:

```bash
# .env
HEADROOM_BACKEND=anthropic
```

Then restart the proxy:

```bash
docker compose down && docker compose up -d
```

**How it works:** Headroom forwards requests directly to Anthropic's API. Your Claude Code OAuth
token is sent as an `Authorization: Bearer` header — Headroom compresses the request body but
passes the authorization header through unchanged. Anthropic recognizes your subscription.
**No API key is required.**

If you leave `HEADROOM_BACKEND` empty (default), Headroom uses `OPENAI_BASE_URL` to point at your
local OpenAI-compatible server (e.g., llama.cpp).

## Configuration

Claude Code (both CLI and VS Code extension) reads settings from `~/.claude/settings.json`.

### Step 1: Create or Edit Claude Settings File

Create or edit `~/.claude/settings.json`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Replace `<YOUR_SERVER_IP>` with your server's IP (e.g., `192.168.1.100`).

That's it. Claude Code will route all inference requests through Headroom, which compresses them before forwarding to the Anthropic API. Your existing OAuth session (Claude Max/Pro subscription) continues to work — the OAuth credentials are forwarded through the proxy automatically.

### Step 2: Reload Claude Code Chat Windows

Close and reopen all Claude Code chat windows in VS Code for the settings to take effect.

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires a bearer token, add `ANTHROPIC_AUTH_TOKEN`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://192.168.1.100:8787",
    "ANTHROPIC_AUTH_TOKEN": "mysecretkey"
  }
}
```

### Model Overrides

If your backend uses different model names:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://192.168.1.100:8787",
    "ANTHROPIC_MODEL": "claude-sonnet-4-20250514",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-haiku-4-20250729",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-4-20250514"
  }
}
```

## Verify the Connection

1. Open a Claude Code chat in VS Code
2. Send a test message
3. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

You should see compression statistics confirming requests flow through Headroom before reaching the Anthropic API.

## Troubleshooting

| Problem | Solution |
|---|---|
| Claude Code ignores custom endpoint | Verify `~/.claude/settings.json` has valid JSON with `env.ANTHROPIC_BASE_URL` |
| "Model not found" errors | Verify the model name matches your backend; use `ANTHROPIC_MODEL` to override |
| No compression in logs | Check that `ANTHROPIC_BASE_URL` points to Headroom (`:8787`) |
| Settings not applying | Reload all Claude Code chat windows after changing `~/.claude/settings.json` |

## References

- [Claude Code — Environment variables](https://code.claude.com/docs/en/env-vars) — Official docs for `~/.claude/settings.json` and `env` key
- [Claude Code — LLM Gateway](https://code.claude.com/docs/en/llm-gateway) — Official docs for routing through proxies/gateways
- [Claude Code — VS Code Extension](https://code.claude.com/docs/en/vs-code) — Official docs for the VS Code extension
