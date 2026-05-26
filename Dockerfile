# ============================================================
# Dockerfile — Python AI app image
# Built for Apple Silicon (linux/arm64). If you ever need to
# run on Intel or deploy to amd64 cloud servers, add:
#   --platform linux/amd64 to your build command.
# ============================================================

# --- Stage 1: dependency builder ---
# We build dependencies in a separate stage so the final image
# is smaller and clean — this is called a multi-stage build.
FROM python:3.12-slim AS builder

# Set working directory inside the build container
WORKDIR /workspace

# Install build tools needed for some Python packages (e.g. numpy, cryptography)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first — Docker caches this layer.
# If requirements.txt hasn't changed, Docker skips the pip install
# on the next build. This is the most important caching trick.
COPY requirements.txt .

# Install into an isolated virtual environment inside the image
RUN python -m venv .venv && \
    .venv/bin/pip install --upgrade pip && \
    .venv/bin/pip install --no-cache-dir -r requirements.txt


# --- Stage 2: runtime image ---
# Start fresh from a clean slim image — no build tools, smaller surface area.
FROM python:3.12-slim AS runtime

WORKDIR /workspace

# Copy only the built virtual environment from the builder stage
COPY --from=builder /workspace/.venv /workspace/.venv

# Make the venv's Python the default for this container
ENV PATH="/workspace/.venv/bin:$PATH"

# Create a non-root user — running as root inside containers is a security risk.
# macOS Note: UID 1000 is standard. If you hit permission errors on bind mounts,
# check that files on your Mac are readable (chmod 644 or 755).
RUN useradd --create-home --uid 1000 appuser
USER appuser

# Copy application source code last — this layer changes most often,
# so putting it last means Docker only rebuilds from here on code changes.
COPY --chown=appuser:appuser app/ /workspace/app/

# Expose the port your app listens on (documents intent; compose does the actual mapping)
EXPOSE 8000

# Default command — override in docker-compose.yml per project
CMD ["python", "app/main.py"]
