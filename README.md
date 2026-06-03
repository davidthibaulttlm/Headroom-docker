# Headroom Proxy for llama.cpp

Docker Compose setup for running [Headroom](https://github.com/chopratejas/headroom) as a compression proxy in front of a remote llama.cpp server.

## What It Does

Headroom sits between your AI client and llama.cpp, compressing all LLM traffic before it reaches the model. This saves **60-95% on tokens** while preserving answer quality through:

- **SmartCrusher** — JSON-aware compression of tool outputs, logs, and RAG chunks
- **CacheAligner** — Prefix stabilization for provider cache hits
- **RollingWindow** — Context window management when messages exceed limits
- **IntelligentContext** — Semantic-aware context scoring and pruning
- **Code-Aware** — Tree-sitter AST-based code compression
- **Memory** — Persistent user memory with relevance-based injection
- **Learning** — Live traffic pattern learning

## Quick Start

### 1. Configure

```bash
cp .env.example .env
# Edit .env with your llama.cpp server address and API key
```

### 2. Build and Start

```bash
docker compose up -d --build
```

### 3. Verify

```bash
curl http://YOUR_SERVER:8787/health
```

### 4. Use

Point any OpenAI-compatible client at the Headroom proxy:

```bash
export OPENAI_BASE_URL=http://YOUR_SERVER:8787/v1
export OPENAI_API_KEY=your-api-key
```

Or with Claude Code / Cursor / Codex:

```bash
# Claude Code
ANTHROPIC_BASE_URL=http://YOUR_SERVER:8787 claude

# Cursor / OpenAI clients
OPENAI_BASE_URL=http://YOUR_SERVER:8787/v1 cursor
```

## Files

| File | Purpose |
|------|---------|
| [`docker-compose.yml`](docker-compose.yml) | Service definition with memory, learning, and code-aware flags |
| [`.env`](.env) | Your local configuration (git-ignored) |
| [`.env.example`](.env.example) | Full reference of all available parameters |
| [`Dockerfile`](Dockerfile) | Custom image with tree-sitter code compression |

## Configuration

See [`.env.example`](.env.example) for every available parameter. Key settings:

| Variable | Default | Description |
|----------|---------|-------------|
| `OPENAI_BASE_URL` | `http://192.168.0.3:8001` | Your llama.cpp server address |
| `OPENAI_API_KEY` | — | API key for llama.cpp (if `--api-key` set) |
| `HEADROOM_PORT` | `8787` | Proxy port on the host |
| `HEADROOM_MODE` | `token` | `token` (max compression) or `cache` (cache stability) |
| `HEADROOM_MEMORY_TOP_K` | `10` | Memories injected as context |
| `HEADROOM_MIN_EVIDENCE` | `5` | Observations before learning persists |
| `HEADROOM_TELEMETRY` | `off` | Set to `on` to enable anonymous telemetry |

## Management

```bash
# Start
docker compose up -d

# Stop
docker compose down

# Rebuild image
docker compose build --no-cache

# View logs
docker compose logs -f

# Restart
docker compose restart
```

## API Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /health` | Health check with status and uptime |
| `GET /stats` | Live session statistics |
| `GET /stats-history` | Historical savings rollups |
| `GET /metrics` | Prometheus-format metrics |
| `POST /v1/chat/completions` | OpenAI-compatible chat (compressed) |
| `POST /v1/messages` | Anthropic-compatible messages (compressed) |
| `POST /v1/compress` | Compression-only endpoint |

## Architecture

```
Your Client (Claude/Cursor/Codex)
        │
        ▼
  Headroom Proxy (:8787)
  ├─ Compress messages
  ├─ Inject memory context
  ├─ Learn patterns
  └─ Forward to backend
        │
        ▼
  llama.cpp Server (:8001)
  └─ Qwen3.6-27B-UD-Q4_K_XL
```

## Integrating Headroom with Claude Code / Cursor

Headroom works as a **drop-in OpenAI-compatible proxy**. Point your AI client's `OPENAI_BASE_URL` at the Headroom proxy instead of directly at the model. All requests flow through Headroom, which compresses them before forwarding to llama.cpp.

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
| **Model** | `llama3` (or whatever model llama.cpp is serving) |

Cursor will now route all chat/completion requests through Headroom → llama.cpp.

### Request Flow

```
Claude Code / Cursor
       │
       │  (compressed by Headroom)
       ▼
  Headroom Proxy (:8787)
  ├─ SmartCrusher (JSON/code compression)
  ├─ CacheAligner (cache hit optimization)
  ├─ Code-Aware (AST-based pruning)
  ├─ Memory (context injection)
  └─ Learning (pattern adaptation)
       │
       ▼
  llama.cpp Server (:8001)
  └─ Qwen3.6-27B-UD-Q4_K_XL
```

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
- [llama.cpp](https://github.com/ggml-org/llama.cpp)
