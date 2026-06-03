# OpenAI Codex — Headroom Proxy Setup

This guide explains how to connect **OpenAI Codex** (CLI or editor integration) to a Headroom compression proxy running in Docker.

## Prerequisites

- Headroom proxy running: `docker compose up -d`
- OpenAI Codex installed

## Configuration

### Environment Variables

Set `OPENAI_BASE_URL` before launching Codex:

```bash
export OPENAI_BASE_URL=http://<YOUR_SERVER_IP>:8787
codex
```

### Persistent Shell Configuration

Add to your shell profile:

```bash
echo 'export OPENAI_BASE_URL=http://192.168.1.100:8787' >> ~/.zshrc
source ~/.zshrc
```

## Optional Settings

### API Key

If your Headroom proxy requires an API key:

```bash
export OPENAI_API_KEY=mysecretkey
```

### Model Selection

```bash
export OPENAI_MODEL=gpt-4o
```

## Verify the Connection

1. Start Codex: `codex`
2. Send a test message
3. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

## Troubleshooting

| Problem | Solution |
|---|---|
| Codex ignores custom endpoint | Verify `OPENAI_BASE_URL` is exported: `echo $OPENAI_BASE_URL` |
| "Model not found" | Use `OPENAI_MODEL` to specify a model your backend supports |
| Connection refused | Verify Headroom is running: `docker compose ps` |
| No compression in logs | Confirm URL points to `:8787` |
