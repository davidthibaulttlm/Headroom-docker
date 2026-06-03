# Claude Code (CLI) — Headroom Proxy Setup

This guide explains how to connect the **Claude Code CLI** to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- Claude Code CLI installed
- Logged into Claude Code: `claude login` (OAuth session required)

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
token (from `claude login`) is sent as an `Authorization: Bearer` header — Headroom compresses
the request body but passes the authorization header through unchanged. Anthropic recognizes your
subscription and bills accordingly. **No API key is required.**

If you leave `HEADROOM_BACKEND` empty (default), Headroom uses `OPENAI_BASE_URL` to point at your
local OpenAI-compatible server (e.g., llama.cpp).

## Configuration

### Option 1: Environment Variable (Quick)

Set `ANTHROPIC_BASE_URL` before launching:

```bash
export ANTHROPIC_BASE_URL=http://<YOUR_SERVER_IP>:8787
claude
```

Claude Code will route all inference requests through Headroom. Your existing OAuth session (Claude Max/Pro subscription) continues to work — credentials are forwarded through the proxy automatically.

### Option 2: Persistent Shell Configuration

Add to your shell profile:

```bash
echo 'export ANTHROPIC_BASE_URL=http://192.168.1.100:8787' >> ~/.zshrc
source ~/.zshrc
```

### Option 3: Claude Settings File

Create or edit `~/.claude/settings.json`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://192.168.1.100:8787"
  }
}
```

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires a bearer token:

```bash
export ANTHROPIC_AUTH_TOKEN=mysecretkey
```

### Model Overrides

```bash
export ANTHROPIC_MODEL=claude-sonnet-4-20250514
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-4-20250729
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-4-20250514
```

## Verify the Connection

1. Start Claude Code: `claude`
2. Send a test message
3. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Claude ignores custom endpoint | Verify `ANTHROPIC_BASE_URL` is exported: `echo $ANTHROPIC_BASE_URL` |
| "Model not found" | Use `ANTHROPIC_MODEL` to override the model name |
| No compression in logs | Confirm URL points to `:8787` |

## References

- [Claude Code — Environment variables](https://code.claude.com/docs/en/env-vars) — Official docs for `ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_MODEL`, etc.
- [Claude Code — LLM Gateway](https://code.claude.com/docs/en/llm-gateway) — Official docs for routing through proxies/gateways

### Option 1: Environment Variable (Quick)

Set `ANTHROPIC_BASE_URL` before launching:

```bash
export ANTHROPIC_BASE_URL=http://<YOUR_SERVER_IP>:8787
claude
```

Claude Code will route all inference requests through Headroom. Your existing OAuth session (Claude Max/Pro subscription) continues to work — credentials are forwarded through the proxy automatically.

### Option 2: Persistent Shell Configuration

Add to your shell profile:

```bash
echo 'export ANTHROPIC_BASE_URL=http://192.168.1.100:8787' >> ~/.zshrc
source ~/.zshrc
```

### Option 3: Claude Settings File

Create or edit `~/.claude/settings.json`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://192.168.1.100:8787"
  }
}
```

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires a bearer token:

```bash
export ANTHROPIC_AUTH_TOKEN=mysecretkey
```

### Model Overrides

```bash
export ANTHROPIC_MODEL=claude-sonnet-4-20250514
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-4-20250729
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-4-20250514
```

## Verify the Connection

1. Start Claude Code: `claude`
2. Send a test message
3. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Claude ignores custom endpoint | Verify `ANTHROPIC_BASE_URL` is exported: `echo $ANTHROPIC_BASE_URL` |
| "Model not found" | Use `ANTHROPIC_MODEL` to override the model name |
| No compression in logs | Confirm URL points to `:8787` |
