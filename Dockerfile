FROM python:3.12-slim

# ─────────────────────────────────────────────
# 1. System packages
# ─────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    curl \
    git \
 && rm -rf /var/lib/apt/lists/*

# ─────────────────────────────────────────────
# 2. Install uv
# ─────────────────────────────────────────────
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# ─────────────────────────────────────────────
# 3. Install Apache Airflow (with official constraints)
#    Must be installed before other packages to avoid conflicts
# ─────────────────────────────────────────────
ARG AIRFLOW_VERSION=2.9.3
RUN uv pip install --system --no-cache \
    "apache-airflow[postgres,google]==${AIRFLOW_VERSION}" \
    --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-${AIRFLOW_VERSION}/constraints-3.12.txt"

# ─────────────────────────────────────────────
# 4. Install remaining project dependencies
# ─────────────────────────────────────────────
WORKDIR /app
COPY pyproject.toml ./
RUN uv pip install --system --no-cache -e ".[dev]"

# ─────────────────────────────────────────────
# 5. Copy project source
# ─────────────────────────────────────────────
COPY . .

# ─────────────────────────────────────────────
# 6. Airflow runtime config
# ─────────────────────────────────────────────
ENV AIRFLOW_HOME=/app/airflow
ENV AIRFLOW__CORE__LOAD_EXAMPLES=False
ENV AIRFLOW__CORE__DAGS_FOLDER=/app/airflow/dags

CMD ["bash"]
