# syntax=docker/dockerfile:1.7
# Enable BuildKit by default: DOCKER_BUILDKIT=1 docker build .

# ─── Stage 1: dependency builder ─────────────────────────────────────────────
FROM python:3.12-slim AS builder

WORKDIR /build

# Mount pip cache across builds so packages are never re-downloaded
COPY app/requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --prefix=/install -r requirements.txt

# ─── Stage 2: lean runtime image ─────────────────────────────────────────────
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Copy only the pre-built site-packages from the builder stage
COPY --from=builder /install /usr/local

# Copy application source
COPY app/ .

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
