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

## References

- [Headroom Documentation](https://headroom-docs.vercel.app/docs/installation)
- [Headroom GitHub](https://github.com/chopratejas/headroom)
- [llama.cpp](https://github.com/ggml-org/llama.cpp)
