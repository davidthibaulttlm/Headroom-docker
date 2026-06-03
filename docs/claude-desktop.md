# Claude Desktop — Headroom Proxy Setup

This guide explains how to connect **Claude Desktop** (the Anthropic desktop application) to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- Claude Desktop installed
- Logged into Claude Desktop with your Anthropic account

## Configuring Headroom to Use Anthropic

To use your **Claude account session** (no API key needed), set `HEADROOM_BACKEND=anthropic`
in your `.env` file:

```bash
# .env
HEADROOM_BACKEND=anthropic
```

Then restart the proxy:

```bash
docker compose down && docker compose up -d
```

**How it works:** Headroom forwards requests directly to Anthropic's API. Claude Desktop's
authentication token is passed through the proxy unchanged. Anthropic recognizes your account
and bills accordingly. **No API key is required.**

If you leave `HEADROOM_BACKEND` empty (default), Headroom uses `OPENAI_BASE_URL` to point at your
local OpenAI-compatible server (e.g., llama.cpp).

## Configuration

### macOS

Edit the config file at `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

### Windows

Edit the config file at `%APPDATA%\Claude\claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

### Linux

Edit the config file at `~/.config/Claude/claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

Claude Desktop will route requests through Headroom. Your existing account session continues to work.

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires an API key:

```json
{
  "apiSettings": {
    "apiBase": "http://192.168.1.100:8787",
    "apiKey": "mysecretkey"
  }
}
```

## Verify the Connection

1. Open Claude Desktop and send a test message
2. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Config file not found | Create the directory and file manually |
| Claude Desktop ignores config | Make sure JSON is valid — use a JSON validator |
| Connection refused | Verify Headroom is running: `docker compose ps` |
| No compression in logs | Confirm `apiBase` points to `:8787` |

## References

- [Claude Desktop — Config file](https://github.com/anthropics/claude-desktop) — Official Claude Desktop repository

- [Claude Desktop — Config file](https://github.com/anthropics/claude-desktop) — Official Claude Desktop repository

### macOS

Edit the config file at `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

### Windows

Edit the config file at `%APPDATA%\Claude\claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

### Linux

Edit the config file at `~/.config/Claude/claude_desktop_config.json`:

```json
{
  "apiSettings": {
    "apiBase": "http://<YOUR_SERVER_IP>:8787"
  }
}
```

Then restart Claude Desktop.

Claude Desktop will route requests through Headroom. Your existing account session continues to work.

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires an API key:

```json
{
  "apiSettings": {
    "apiBase": "http://192.168.1.100:8787",
    "apiKey": "mysecretkey"
  }
}
```

## Verify the Connection

1. Open Claude Desktop and send a test message
2. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Config file not found | Create the directory and file manually |
| Claude Desktop ignores config | Make sure JSON is valid — use a JSON validator |
| Connection refused | Verify Headroom is running: `docker compose ps` |
| No compression in logs | Confirm `apiBase` points to `:8787` |
