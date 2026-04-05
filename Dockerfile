# ── Stage 1: Build & Test ──────────────────────────────────────────────────────
FROM python:3.11-slim AS builder

WORKDIR /build
COPY app/requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

COPY app/ ./app/
COPY tests/ ./tests/

# Run tests during build — fail fast if tests break
RUN pip install pytest pytest-cov \
    && python -m pytest tests/ -v --tb=short

# ── Stage 2: Production Image ──────────────────────────────────────────────────
FROM python:3.11-slim

# Security: non-root user
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

WORKDIR /app
COPY --from=builder /build/app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY --from=builder /build/app/ .

USER appuser

ENV PORT=5000 \
    APP_VERSION=1.0.0 \
    DEPLOY_ENV=production

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--timeout", "60", "app:app"]
