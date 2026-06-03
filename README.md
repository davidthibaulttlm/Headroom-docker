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
│  └─ Points OPENAI_BASE_URL to :8787                         │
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

## Integrating Headroom with Claude Code / Cursor

Headroom works as a **drop-in OpenAI-compatible proxy**. Point your AI client's `OPENAI_BASE_URL` at the Headroom proxy instead of directly at the model. All requests flow through Headroom, which compresses them before forwarding to your LLM backend.

### Claude Code

Set the environment variable before launching:

```bash
# Point Claude Code through Headroom
export OPENAI_BASE_URL=http://<YOUR_SERVER_IP>:8787
export OPENAI_API_KEY=mysecretkey

# Then launch Claude Code as usual
claude
```

Or add to your `~/.bashrc` / `~/.zshrc` for persistence:

```bash
echo 'export OPENAI_BASE_URL=http://192.168.0.3:8787' >> ~/.zshrc
echo 'export OPENAI_API_KEY=mysecretkey' >> ~/.zshrc
source ~/.zshrc
```

### Cursor

In Cursor, go to **Settings → General → Proxy** (or **API Settings**):

| Setting | Value |
|---|---|
| **API Provider** | OpenAI Compatible |
| **API Base URL** | `http://<YOUR_SERVER_IP>:8787` |
| **API Key** | `mysecretkey` (or whatever you set in `.env`) |
| **Model** | Your backend model name |

Cursor will now route all chat/completion requests through Headroom → your LLM backend.

## API Mode vs OAuth Mode — Cost Comparison

Headroom supports two authentication modes when connecting to provider APIs. Understanding the difference is critical for cost management.

### API Key Mode (Default)

Headroom forwards your API key directly to the backend. Every token that reaches the model is **billed at full price**.

| | Without Headroom | With Headroom |
|---|---|---|
| Input tokens | 10,000 | ~2,000 (80% reduction) |
| Cost (example) | $0.10 | $0.02 |
| Savings | — | **~80%** |

Headroom compresses your prompts before they reach the model, so you pay for far fewer tokens. The API key is simply passed through — Headroom does not manage billing.

### OAuth Mode

When using OAuth (e.g., Claude's built-in authentication), the provider manages billing on their side. Headroom **cannot compress tokens** in this mode because:

1. OAuth requests are authenticated end-to-end between the client and provider
2. The provider sees the original uncompressed request
3. You are billed for every token the provider processes

| | API Key + Headroom | OAuth (Direct) |
|---|---|---|
| Compression | ✅ Enabled | ❌ Not possible |
| Token savings | 60-95% | 0% |
| Billing control | You control the key | Provider-managed |
| Best for | Cost-conscious users | Enterprise SSO setups |

### Recommendation

**Use API Key mode** with Headroom for maximum savings. Set `OPENAI_BASE_URL` to your Headroom proxy and pass your API key through the proxy. This ensures all compression, caching, and context optimization happens before tokens are counted against your billing.

## References

- [Headroom Documentation](https://headroom-docs.vercel.app/docs/installation)
- [Headroom GitHub](https://github.com/chopratejas/headroom)
