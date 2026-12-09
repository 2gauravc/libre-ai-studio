# libre-ai-studio

[LibreChat](https://www.librechat.ai) AI studio, run entirely in Docker. Nothing else is installed on your machine: no Node.js, no MongoDB, no `npm install`.

## What runs

| Service | Container | Purpose |
|---|---|---|
| `api` | `librechat` | LibreChat web UI + API, on http://localhost:3080 |
| `mongodb` | `librechat-mongodb` | Users and conversations |
| `meilisearch` | `librechat-meilisearch` | Conversation search |
| `vectordb` + `rag_api` | *(optional, `rag` profile)* | Chat with uploaded files |

All data lives in Docker named volumes, so it survives `docker compose down` / `up`.

## Prerequisites

- Docker with the Compose plugin (`docker compose version` should work)
- An API key from at least one provider (e.g. [Anthropic](https://console.anthropic.com), [OpenAI](https://platform.openai.com/api-keys)), or let each user enter their own key in the UI

## Setup

```bash
# 1. Create .env and generate the secrets (CREDS_KEY, CREDS_IV, JWT_SECRET, JWT_REFRESH_SECRET, MEILI_MASTER_KEY)
./scripts/generate-secrets.sh

# 2. Optional: put your provider keys in .env
#    ANTHROPIC_API_KEY=sk-ant-...
#    OPENAI_API_KEY=sk-...
#    (leave them as `user_provided` to let each user enter their own key in the UI)

# 3. Start
docker compose up -d
```

Open http://localhost:3080, register an account and start chatting. The first account registered becomes the admin.

The script only needs `sh`. It uses `openssl` if present, otherwise `/dev/urandom`. Re-running it never overwrites secrets that are already set. To make them by hand instead, copy `.env.example` to `.env` and use `openssl rand -hex 32` (for `CREDS_KEY`, `JWT_SECRET`, `JWT_REFRESH_SECRET`) or `openssl rand -hex 16` (for `CREDS_IV`, `MEILI_MASTER_KEY`).

> Keep `.env` private and back it up. Changing `CREDS_KEY`/`CREDS_IV` makes API keys users saved unreadable; changing `JWT_*` logs everyone out.

## Everyday commands

| Task | Command |
|---|---|
| Start | `docker compose up -d` |
| Stop (keeps data) | `docker compose down` |
| Status | `docker compose ps` |
| Logs | `docker compose logs -f api` |
| Apply `.env` / `librechat.yaml` changes | `docker compose up -d --force-recreate api` |
| Update | change the tag in `LIBRECHAT_IMAGE` (see `.env.example`), then `docker compose pull && docker compose up -d` |
| Delete everything, including all chats | `docker compose down -v` |

## Configuration

- **`.env`**: secrets, provider keys, ports and account options. See `.env.example` for every setting used here and the [LibreChat .env reference](https://www.librechat.ai/docs/configuration/dotenv) for the rest.
- **`librechat.yaml`**: app configuration, such as interface options and custom OpenAI-compatible endpoints (Ollama, OpenRouter, ...). It's mounted read-only into the container. Reference: [librechat.yaml docs](https://www.librechat.ai/docs/configuration/librechat_yaml).
- **`docker-compose.override.yml`** (git-ignored): put local changes to the compose setup here instead of editing `docker-compose.yml`.

The LibreChat image is pinned to a release (`v0.8.9`) so restarts don't silently upgrade.

## Optional: chat with files (RAG)

1. In `.env`, uncomment `RAG_API_URL` and the embeddings settings, and set `RAG_OPENAI_API_KEY` and `POSTGRES_PASSWORD`.
2. Start with the profile: `docker compose --profile rag up -d`

## Not covered

HTTPS / reverse proxy and production hardening are not set up. Run this on a trusted network or put it behind a TLS-terminating proxy.
