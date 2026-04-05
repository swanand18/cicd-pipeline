#!/bin/bash
# ============================================================
#  deploy.sh — Runs ON the EC2 instance via SSH
#  Usage: deploy.sh <S3_BUCKET> <BUILD_NUMBER> <ARTIFACT_NAME> <APP_VERSION>
# ============================================================
set -euo pipefail

S3_BUCKET="$1"
BUILD_NUMBER="$2"
ARTIFACT_NAME="$3"
APP_VERSION="$4"

APP_DIR="/opt/cicd-demo"
BACKUP_DIR="/opt/cicd-demo-backups"
AWS_REGION="ap-south-1"
APP_PORT=5000
SERVICE_NAME="cicd-demo"

echo "================================================"
echo "  🚀 Deploying ${ARTIFACT_NAME}"
echo "  Version : ${APP_VERSION}"
echo "  Build   : #${BUILD_NUMBER}"
echo "================================================"

# ── 1. Backup current deployment ──────────────────────────
if [ -d "${APP_DIR}" ]; then
    echo "[1/6] Backing up current deployment..."
    mkdir -p "${BACKUP_DIR}"
    BACKUP_FILE="${BACKUP_DIR}/backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    tar -czf "${BACKUP_FILE}" -C "${APP_DIR}" . 2>/dev/null || true
    # Keep only last 3 backups
    ls -t "${BACKUP_DIR}"/*.tar.gz 2>/dev/null | tail -n +4 | xargs rm -f || true
    echo "   Backup saved: ${BACKUP_FILE}"
fi

# ── 2. Download artifact from S3 ──────────────────────────
echo "[2/6] Downloading artifact from S3..."
TEMP_DIR=$(mktemp -d)
aws s3 cp \
    "s3://${S3_BUCKET}/releases/cicd-demo/${BUILD_NUMBER}/${ARTIFACT_NAME}" \
    "${TEMP_DIR}/${ARTIFACT_NAME}" \
    --region "${AWS_REGION}"
echo "   Downloaded to ${TEMP_DIR}/${ARTIFACT_NAME}"

# ── 3. Extract artifact ───────────────────────────────────
echo "[3/6] Extracting artifact..."
mkdir -p "${APP_DIR}"
tar -xzf "${TEMP_DIR}/${ARTIFACT_NAME}" -C "${APP_DIR}"
rm -rf "${TEMP_DIR}"

# ── 4. Install dependencies ───────────────────────────────
echo "[4/6] Installing Python dependencies..."
cd "${APP_DIR}"
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip --quiet
pip install -r app/requirements.txt --quiet
deactivate

# Write version file
echo "${APP_VERSION}" > "${APP_DIR}/.version"
echo "${BUILD_NUMBER}" > "${APP_DIR}/.build"

# ── 5. Restart the service ────────────────────────────────
echo "[5/6] Restarting service..."
cat > /etc/systemd/system/${SERVICE_NAME}.service <<EOF
[Unit]
Description=CI/CD Demo Flask App
After=network.target

[Service]
User=ec2-user
WorkingDirectory=${APP_DIR}/app
Environment="APP_VERSION=${APP_VERSION}"
Environment="BUILD_NUMBER=${BUILD_NUMBER}"
Environment="DEPLOY_ENV=production"
Environment="PORT=${APP_PORT}"
ExecStart=${APP_DIR}/venv/bin/gunicorn \
    --bind 0.0.0.0:${APP_PORT} \
    --workers 2 \
    --timeout 60 \
    --access-logfile /var/log/${SERVICE_NAME}/access.log \
    --error-logfile /var/log/${SERVICE_NAME}/error.log \
    app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

mkdir -p /var/log/${SERVICE_NAME}
chown ec2-user /var/log/${SERVICE_NAME}

systemctl daemon-reload
systemctl enable ${SERVICE_NAME}
systemctl restart ${SERVICE_NAME}

# ── 6. Health check ───────────────────────────────────────
echo "[6/6] Running health check..."
sleep 5
MAX_RETRIES=5
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${APP_PORT}/health" || echo "000")
    if [ "${HTTP_STATUS}" = "200" ]; then
        echo "   ✅ Health check PASSED (HTTP ${HTTP_STATUS})"
        break
    fi
    echo "   ⏳ Waiting... attempt $((RETRY+1))/${MAX_RETRIES} (HTTP ${HTTP_STATUS})"
    RETRY=$((RETRY+1))
    sleep 5
done

if [ $RETRY -eq $MAX_RETRIES ]; then
    echo "   ❌ Health check FAILED after ${MAX_RETRIES} attempts"
    echo "   ↩️  Rolling back..."
    # Rollback logic
    LATEST_BACKUP=$(ls -t "${BACKUP_DIR}"/*.tar.gz 2>/dev/null | head -1)
    if [ -n "${LATEST_BACKUP}" ]; then
        tar -xzf "${LATEST_BACKUP}" -C "${APP_DIR}"
        systemctl restart ${SERVICE_NAME}
        echo "   ✅ Rollback complete from ${LATEST_BACKUP}"
    fi
    exit 1
fi

echo ""
echo "================================================"
echo "  ✅ DEPLOYMENT SUCCESSFUL"
echo "  App     : ${SERVICE_NAME}"
echo "  Version : ${APP_VERSION}"
echo "  Port    : ${APP_PORT}"
echo "================================================"
