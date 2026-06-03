# Headroom Proxy

Docker Compose setup for [Headroom](https://github.com/chopratejas/headroom) as a compression proxy in front of any OpenAI-compatible LLM backend.

## What It Does

Headroom sits between your AI client and your LLM backend, compressing all traffic before it reaches the model. This saves **60-95% on tokens** while preserving answer quality through:

- **SmartCrusher** — JSON-aware compression of tool outputs, logs, and RAG chunks
- **CacheAligner** — Prefix stabilization for provider cache hits
- **RollingWindow** — Context window management when messages exceed limits
- **IntelligentContext** — Semantic-aware context scoring and pruning
- **Code-Aware** — Tree-sitter AST-based code compression
- **Memory** — Persistent user memory with relevance-based injection
- **Learning** — Live traffic pattern learning

## Quick Start

1. Configure [`.env`](.env) from [`.env.example`](.env.example)
2. `docker compose up -d`
3. Point your AI client at `http://<YOUR_SERVER_IP>:8787`

### Key Settings

| Variable | Default | Description |
|---|---|---|
| `OPENAI_BASE_URL` | `http://localhost:8001` | Your LLM backend endpoint |
| `OPENAI_API_KEY` | — | API key for your backend |
| `HEADROOM_PORT` | `8787` | Port the proxy listens on |
| `HEADROOM_MODE` | `token` | Compression mode (`token` or `cache`) |
| `HEADROOM_MEMORY_TOP_K` | `10` | Top memories to inject |
| `HEADROOM_MIN_EVIDENCE` | `5` | Min observations before learning |
| `HEADROOM_TELEMETRY` | `off` | Enable/disable telemetry |

### Managing the Proxy

```bash
# Start
docker compose up -d

# Stop
docker compose down

# View logs
docker compose logs -f

# Restart after config changes
docker compose restart
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  Your AI Client (Claude Code, Cursor, etc.)                 │
│  └─ Points API base URL to :8787                            │
└──────────────────────────────────┬──────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────┐
│  Headroom Proxy (:8787)                                     │
│  ├─ SmartCrusher (JSON/code compression)                    │
│  ├─ CacheAligner (cache hit optimization)                   │
│  ├─ Code-Aware (AST-based pruning)                          │
│  ├─ Memory (context injection)                              │
│  └─ Learning (pattern adaptation)                           │
└──────────────────────────────────┬──────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────┐
│  Your LLM Backend                                            │
│  └─ Any OpenAI-compatible API                               │
└─────────────────────────────────────────────────────────────┘
```

## Endpoints

| Method | Path | Description |
|---|---|---|
| `GET` | `/health` | Health check |
| `GET` | `/stats` | Current compression statistics |
| `GET` | `/stats-history` | Historical stats |
| `GET` | `/metrics` | Prometheus-style metrics |
| `POST` | `/v1/chat/completions` | Proxied chat completions |
| `POST` | `/v1/completions` | Proxied completions |

## Connecting Your IDE to Headroom

Headroom works as a **drop-in OpenAI-compatible proxy**. Point your AI client's base URL at the Headroom proxy and all requests will be compressed before reaching your LLM backend.

### IDE-Specific Setup Guides

| Client | Guide |
|---|---|
| Claude Code (CLI) | [`docs/claude-code-cli.md`](docs/claude-code-cli.md) |
| Claude Desktop | [`docs/claude-desktop.md`](docs/claude-desktop.md) |
| OpenAI Codex | [`docs/codex.md`](docs/codex.md) |
| Cursor | [`docs/cursor.md`](docs/cursor.md) |
| VS Code + Claude Code Extension | [`docs/vscode-claude-code.md`](docs/vscode-claude-code.md) |

### Connection Modes

Headroom supports two ways to connect, depending on your setup:

#### 1. OpenAI-Compatible Provider

Point your IDE at the Headroom proxy as an OpenAI-compatible endpoint. Headroom compresses the request, then forwards it to your configured LLM backend.

```
IDE → Headroom (:8787) → Compressed → Your LLM Backend
```

Configure your IDE with:

| Setting | Value |
|---|---|
| **API Base URL** | `http://<YOUR_SERVER_IP>:8787` |
| **Model** | Your backend model name |

#### 2. Direct Connection (Claude Code / Extensions) — OAuth Subscription

Claude Code and compatible extensions can connect directly through Headroom using `ANTHROPIC_BASE_URL`. Your existing OAuth session (from `claude login` or Claude Desktop) continues to work — credentials are forwarded through the proxy automatically. **No API key required.**

```
IDE → Headroom (:8787) → Compressed → Anthropic API
```

**Prerequisite — Configure Headroom backend:** Set `HEADROOM_BACKEND=anthropic` in your `.env` file:

```bash
# .env
HEADROOM_BACKEND=anthropic
```

Then restart: `docker compose down && docker compose up -d`

**How it works:** `HEADROOM_BACKEND=anthropic` tells Headroom to forward requests directly to
Anthropic's API. Your OAuth token (from `claude login`) is passed through the proxy unchanged in
the `Authorization: Bearer` header. Anthropic recognizes your subscription and bills accordingly.

Configure with:

| Setting | Value |
|---|---|
| **ANTHROPIC_BASE_URL** | `http://<YOUR_SERVER_IP>:8787` |

### Verify the Connection

After configuring your IDE:

1. Send a test message
2. Check Headroom logs for compression activity:

```bash
docker compose logs -f
```

You should see compression statistics confirming requests flow through Headroom before reaching your LLM backend.

## References

- [Headroom Documentation](https://headroom-docs.vercel.app/docs/installation)
- [Headroom GitHub](https://github.com/chopratejas/headroom)
- [Claude Code — Environment variables](https://code.claude.com/docs/en/env-vars) — `ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`, etc.
- [Claude Code — LLM Gateway](https://code.claude.com/docs/en/llm-gateway) — Routing Claude Code through proxies
