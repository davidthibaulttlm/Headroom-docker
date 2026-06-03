# VS Code + Claude Code Extension — Headroom Proxy Setup

This guide explains how to connect the **Claude Code VS Code extension** to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- VS Code installed
- Claude Code extension installed from the VS Code Marketplace

## Configuration

### Step 1: Open VS Code Settings (JSON)

1. Open VS Code
2. Press **Ctrl+Shift+P** (or **Cmd+Shift+P** on macOS)
3. Type **"Preferences: Open Settings (JSON)"** and select it

### Step 2: Set ANTHROPIC_BASE_URL

Add `ANTHROPIC_BASE_URL` to route Claude Code through Headroom:

```json
{
  "claudeCode.environmentVariables": [
    {
      "name": "ANTHROPIC_BASE_URL",
      "value": "http://<YOUR_SERVER_IP>:8787"
    }
  ]
}
```

Replace `<YOUR_SERVER_IP>` with your server's IP (e.g., `192.168.1.100`).

That's it. Claude Code will route all inference requests through Headroom, which compresses them before forwarding to the Anthropic API. Your existing OAuth session (Claude Max/Pro subscription) continues to work — the OAuth credentials are forwarded through the proxy automatically.

### Step 3: Reload Claude Code Chat Windows

Close and reopen all Claude Code chat windows for the settings to take effect.

## Optional Settings

### Proxy Requires Its Own Authentication

If your Headroom proxy requires a bearer token, add `ANTHROPIC_AUTH_TOKEN`:

```json
{
  "claudeCode.environmentVariables": [
    {
      "name": "ANTHROPIC_BASE_URL",
      "value": "http://192.168.1.100:8787"
    },
    {
      "name": "ANTHROPIC_AUTH_TOKEN",
      "value": "mysecretkey"
    }
  ]
}
```

### Model Overrides

If your backend uses different model names:

```json
{
  "claudeCode.environmentVariables": [
    {
      "name": "ANTHROPIC_BASE_URL",
      "value": "http://192.168.1.100:8787"
    },
    {
      "name": "ANTHROPIC_MODEL",
      "value": "claude-sonnet-4-20250514"
    },
    {
      "name": "ANTHROPIC_DEFAULT_HAIKU_MODEL",
      "value": "claude-haiku-4-20250729"
    },
    {
      "name": "ANTHROPIC_DEFAULT_SONNET_MODEL",
      "value": "claude-sonnet-4-20250514"
    }
  ]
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
| Claude Code ignores custom endpoint | Use `claudeCode.environmentVariables` (camelCase), not `claude-code.environmentVariables` |
| "Model not found" errors | Verify the model name matches your backend; use `ANTHROPIC_MODEL` to override |
| No compression in logs | Check that `ANTHROPIC_BASE_URL` points to Headroom (`:8787`) |
| Settings not applying | Reload all Claude Code chat windows after changing `settings.json` |
