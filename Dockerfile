FROM python:3.11-slim

# 1. Install essential system packages (git for dbt packages, curl & certs for HTTPS/OAuth)
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 2. Install uv directly from the official image
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# 3. Configure Python and uv environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /usr/app

# 4. Copy dependency files first to maximize Docker layer caching
COPY pyproject.toml uv.lock ./

# 5. Install dbt v2 and any other project dependencies into /opt/venv
RUN uv sync --locked --no-install-project

# 6. Default to an interactive shell (overridden in CI by dbt commands)
CMD ["bash"]