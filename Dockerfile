FROM python:3.11-slim

# 1. Install git (needed for dbt packages)
RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

# 2. Install uv directly inside the container
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /usr/app

# 3. Put the virtual env outside the mounted volume so Windows doesn't slow it down
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
ENV UV_LINK_MODE=copy

# 4. Copy only dependency files first (for fast Docker caching)
COPY pyproject.toml uv.lock ./

# 5. Install everything defined in uv.lock (skip building the project itself)
RUN uv sync --locked --no-install-project

RUN python -c "import urllib.request, tarfile; urllib.request.urlretrieve('https://github.com/duckdb/duckdb/releases/latest/download/duckdb-cli-linux-amd64.tar.gz', '/tmp/duckdb.tar.gz'); tarfile.open('/tmp/duckdb.tar.gz').extractall('/usr/local/bin')" \
    && chmod +x /usr/local/bin/duckdb \
    && rm /tmp/duckdb.tar.gz

CMD ["bash"]