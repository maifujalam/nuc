#!/opt/homebrew/bin/bash
#!/usr/bin/env bash

set -euo pipefail

HOST="${1:-argocd.nuc.com}"
PORT="${2:-443}"

OUTPUT_DIR="${HOME}/certificates"
CERT_FILE="${OUTPUT_DIR}/${HOST}.crt"

mkdir -p "$OUTPUT_DIR"

echo "========================================"
echo "Exporting certificate from ${HOST}:${PORT}"
echo "========================================"

# Download the server certificate
openssl s_client \
    -connect "${HOST}:${PORT}" \
    -servername "${HOST}" \
    -showcerts \
    </dev/null 2>/dev/null \
    | openssl x509 -outform PEM > "$CERT_FILE"

# Validate certificate
if ! openssl x509 -in "$CERT_FILE" -noout >/dev/null 2>&1; then
    echo "ERROR: Unable to export certificate"
    rm -f "$CERT_FILE"
    exit 1
fi

echo ""
echo "Certificate exported successfully:"
echo "$CERT_FILE"

echo ""
echo "Certificate details:"
openssl x509 \
    -in "$CERT_FILE" \
    -noout \
    -subject \
    -issuer \
    -dates \
    -fingerprint \
    -sha256 \
    -ext subjectAltName

echo ""
echo "========================================"
echo "Certificate export completed"
echo "========================================"