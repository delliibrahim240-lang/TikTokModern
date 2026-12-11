#!/usr/bin/env bash
set -euo pipefail

# Inject TikTokModern (.deb or .dylib) into a decrypted TikTok .ipa using Cyan (pyzule-rw).
# Usage:
#   ./scripts/patch-ipa.sh <decrypted_tiktok.ipa> [tweak.deb|tweak.dylib] [output.ipa]

if [ $# -lt 1 ]; then
  echo "Usage: $0 <decrypted_tiktok.ipa> [tweak_file] [output.ipa]" >&2
  echo "Example: $0 ./TikTok_decrypted.ipa ./dist/TikTokModern.deb ./TikTokModern.ipa" >&2
  exit 1
fi

INPUT_IPA="$1"
TWEAK_FILE="${2:-./dist/TikTokModern.deb}"
OUTPUT_IPA="${3:-./TikTokModern.ipa}"
APP_NAME="${APP_NAME:-}"
BUNDLE_ID="${BUNDLE_ID:-}"
REMOVE_EXTENSIONS="${REMOVE_EXTENSIONS:-1}"
THIN_ARM64="${THIN_ARM64:-1}"

if [ ! -f "$INPUT_IPA" ]; then
  echo "Error: Input IPA not found: $INPUT_IPA" >&2
  exit 1
fi

if [ ! -f "$TWEAK_FILE" ]; then
  echo "Error: Tweak file not found: $TWEAK_FILE" >&2
  echo "Download TikTokModern.deb or TikTokModern.dylib from GitHub Actions artifacts first." >&2
  exit 1
fi

if ! command -v cyan >/dev/null 2>&1; then
  echo "Cyan not found on PATH — installing into ./.cyan-venv..."
  python3 -m venv .cyan-venv
  ./.cyan-venv/bin/pip install --upgrade pip
  ./.cyan-venv/bin/pip install --force-reinstall https://github.com/asdfzxcvbn/pyzule-rw/archive/main.zip
  CYAN_BIN="./.cyan-venv/bin/cyan"
else
  CYAN_BIN="$(command -v cyan)"
fi

CYAN_ARGS=(-i "$INPUT_IPA" -f "$TWEAK_FILE" -o "$OUTPUT_IPA" -u -w --overwrite)
if [ "$REMOVE_EXTENSIONS" = "1" ]; then
  CYAN_ARGS+=(-e)
fi
if [ "$THIN_ARM64" = "1" ]; then
  CYAN_ARGS+=(-q)
fi
if [ -n "$APP_NAME" ]; then
  CYAN_ARGS+=(-n "$APP_NAME")
fi
if [ -n "$BUNDLE_ID" ]; then
  CYAN_ARGS+=(-b "$BUNDLE_ID")
fi

echo "Running: $CYAN_BIN ${CYAN_ARGS[*]}"
"$CYAN_BIN" "${CYAN_ARGS[@]}"
echo "Done: $OUTPUT_IPA"
