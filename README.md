# 🐳 Docker Config — AI Project Template

> A reusable Docker setup for Python + AI projects on macOS (Apple Silicon).
> Built and maintained by Reece Jollivet.

---

## 📋 What This Is

This template gives you a ready-to-run Docker environment every time you start a new AI or code project. Instead of installing Python, libraries, and tools directly on your Mac, everything runs inside containers — isolated, reproducible, and easy to reset.

**What's included:**
- 🐍 Python 3.12 with a curated set of AI libraries pre-installed
- ⚡ Redis for caching LLM responses, task queues, or session state
- 🗂️ Smart volume setup so your code edits appear in the container instantly
- 🔒 `.env` based secrets management — no API keys ever touch your image
- 🍎 Optimised for Apple Silicon (M1/M2/M3/M4) — uses native ARM64 images

---

## 🖥️ System Info (at setup time)

| Item | Value |
|---|---|
| macOS | 26.2 (Darwin 25.2.0) |
| Chip | Apple Silicon ARM64 |
| Docker Desktop | 29.5.2 |
| Docker Compose | v5.1.3 |
| Python in container | 3.12-slim |

---

## ⚠️ Important: Increase Docker Memory

By default Docker Desktop was allocated only **~3.8 GB RAM**. For AI projects (especially anything using local models or LangChain), you should raise this.

**How to fix:**
1. Open **Docker Desktop**
2. Go to **Settings → Resources**
3. Set **Memory** to at least **8 GB** (more if you have it)
4. Set **CPUs** to at least **4**
5. Click **Apply & Restart**

---

## 📁 File Structure

```
ai-template/
├── 📄 docker-compose.yml   # Defines all services (app + Redis)
├── 📄 Dockerfile           # Builds your Python app image (multi-stage)
├── 📄 requirements.txt     # Python packages installed into the image
├── 📄 .env.example         # Template for your API keys and config
├── 📄 .env                 # Your actual secrets (NOT committed to git)
├── 📄 .dockerignore        # Tells Docker what NOT to copy into images
├── 📄 .gitignore           # Keeps secrets and noise out of git
└── 📁 app/
    └── 📄 main.py          # Starter entry point — replace with your code
```

---

## 🚀 Quick Start (New Project)

### Step 1 — Copy this template

```bash
cp -r ~/Documents/docker-projects/ai-template ~/Documents/docker-projects/my-new-project
cd ~/Documents/docker-projects/my-new-project
```

### Step 2 — Set up your secrets

```bash
cp .env.example .env
# Now open .env in VS Code and fill in your API keys
code .env
```

### Step 3 — Build and start

```bash
# First time (or after changing requirements.txt):
docker compose build

# Start all services:
docker compose up

# Or run in the background:
docker compose up -d
```

### Step 4 — Verify it's running

```bash
# See running containers:
docker ps

# See logs from the app:
docker compose logs app

# See logs from Redis:
docker compose logs redis
```

### Step 5 — Stop when done

```bash
docker compose down
```

---

## 🔧 Day-to-Day Commands

| What you want to do | Command |
|---|---|
| Start everything | `docker compose up` |
| Start in background | `docker compose up -d` |
| Stop everything | `docker compose down` |
| Rebuild after code changes | `docker compose up --build` |
| Rebuild after requirements change | `docker compose build` then `docker compose up` |
| Open a terminal inside the app | `docker exec -it ai_app bash` |
| See app logs live | `docker compose logs -f app` |
| See all container resource usage | `docker stats` |
| Remove all volumes (full reset) | `docker compose down -v` |

---

## 📦 What's Pre-installed (requirements.txt)

| Library | Purpose |
|---|---|
| `anthropic` | Claude API — talk to Claude models |
| `openai` | OpenAI API — GPT models and embeddings |
| `langchain` | Orchestrate multi-step AI pipelines |
| `fastapi` + `uvicorn` | Build an HTTP API for your AI app |
| `pydantic` | Data validation |
| `redis` | Connect to the Redis service |
| `python-dotenv` | Load `.env` variables automatically |
| `requests` | Simple HTTP calls |

To add more packages: edit `requirements.txt`, then run `docker compose build`.

---

## 🍎 macOS / Apple Silicon Notes

**VirtioFS (file sync performance):**
In Docker Desktop → Settings → General, make sure **VirtioFS** is the selected file sharing implementation. It's significantly faster than the old gRPC-FUSE option for syncing your code into containers.

**Named volumes for dependencies:**
The `.venv` Python environment is stored in a **named Docker volume** (`app_deps`), not a bind mount. This means Python package reads/writes happen inside the VM rather than crossing the macOS ↔ VM boundary — which is the main source of slowness. Your `app/` source code is a bind mount so edits appear instantly.

**Platform:**
All images in this setup are multi-arch and have native ARM64 builds — no Rosetta 2 emulation needed. If you ever pull an image that doesn't have an ARM64 build, add `platform: linux/amd64` to that service in docker-compose.yml and Docker will use Rosetta to emulate it (with a small performance cost).

**File permissions:**
The app runs as `appuser` (UID 1000) inside the container. If you ever see `Permission denied` errors on files in `./app/`, run:
```bash
chmod -R 755 ./app
```

---

## 🔑 Secrets & API Keys

Never put secrets directly in `Dockerfile` or `docker-compose.yml`.

The correct flow:
1. Add variable names to `.env.example` (so others know what's needed)
2. Put real values in `.env` (this file is gitignored)
3. Reference them in `docker-compose.yml` via `env_file: - .env`
4. Inside Python, access with `os.getenv("MY_KEY")`

---

## 🛠️ VS Code Integration

For the best experience editing containerised projects in VS Code:

1. Install the **Dev Containers** extension (ms-vscode-remote.remote-containers)
2. Open this folder in VS Code: `code ~/Documents/docker-projects/ai-template`
3. When prompted "Reopen in Container", click yes — VS Code will attach directly into the running container

This means your terminal, linter, and autocomplete all run against the container's Python environment.

---

## 🧠 What Was Set Up (Setup Summary)

This section documents exactly what was done during the initial Docker setup so you have a clear reference.

### Environment check
- Confirmed Docker Desktop 29.5.2 is installed and running
- Confirmed Docker Compose v5.1.3 is available
- Identified machine as Apple Silicon (ARM64, `aarch64`)
- macOS version: 26.2 / Darwin 25.2.0
- Docker RAM allocation at setup time: **3.8 GB** (flagged as low — recommended 8 GB)
- Ran `hello-world` smoke test to confirm Docker daemon is healthy

### Files created
| File | What it does |
|---|---|
| `docker-compose.yml` | Defines the `app` and `redis` services, networks, and volumes |
| `Dockerfile` | Multi-stage build: builder stage installs deps, runtime stage is clean and small |
| `requirements.txt` | Core AI libraries: anthropic, openai, langchain, fastapi, redis, etc. |
| `.env.example` | Documents what environment variables the project needs |
| `.env` | Your actual secrets (gitignored) |
| `.dockerignore` | Prevents secrets, `.pyc` files, and macOS noise from entering the image |
| `.gitignore` | Keeps `.env` and Python noise out of version control |
| `app/main.py` | Starter script that verifies Redis connection and env var presence |

### Architecture decisions
- **Multi-stage Dockerfile** — build tools (gcc, git, etc.) are only in the builder stage; the final runtime image is clean and smaller
- **Named volume for `.venv`** — Python packages live in a Docker-managed volume, not a bind mount, avoiding macOS file sync overhead
- **Bind mount for `./app`** — source code is bind-mounted so edits in VS Code appear in the container instantly without rebuilding
- **Health check on Redis** — the `app` service waits for Redis to pass its health check before starting, preventing race conditions
- **Non-root user** — the app runs as `appuser` (UID 1000), not root, which is standard security practice

---

## 📚 Next Steps

- [ ] Raise Docker Desktop memory to 8 GB
- [ ] Add your real API keys to `.env`
- [ ] Replace `app/main.py` with your actual project code
- [ ] Install the VS Code Dev Containers extension
- [ ] When starting a new project, copy this template folder and rename it
