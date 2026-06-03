# Cursor — Headroom Proxy Setup

This guide explains how to connect **Cursor** IDE to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- Cursor IDE installed

## Configuration

### Using Cursor Settings UI

1. Open Cursor
2. Go to **Settings → General → API Settings** (or **Settings → Features → Chat**)
3. Configure the following:

| Setting | Value |
|---|---|
| **API Provider** | OpenAI Compatible |
| **API Base URL** | `http://<YOUR_SERVER_IP>:8787` |
| **API Key** | Your Headroom API key (from `.env`) |
| **Model** | Your backend model name (e.g., `gpt-4o`, `claude-sonnet-4-20250514`) |

4. Click **Save**

### Using Cursor's Config File

Alternatively, edit Cursor's config file:

- **macOS**: `~/Library/Application Support/Cursor/User/settings.json`
- **Windows**: `%APPDATA%\Cursor\User\settings.json`
- **Linux**: `~/.config/Cursor\User\settings.json`

```json
{
  "cursor.apiBase": "http://<YOUR_SERVER_IP>:8787",
  "cursor.apiKey": "mysecretkey"
}
```

## Verify the Connection

1. Open a chat window in Cursor
2. Send a test message
3. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Cursor uses built-in API instead | Make sure "API Provider" is set to "OpenAI Compatible", not "Built-in" |
| "Model not found" | Verify the model name matches what your backend exposes |
| Connection refused | Verify Headroom is running: `docker compose ps` |
| No compression in logs | Confirm base URL points to `:8787` |
