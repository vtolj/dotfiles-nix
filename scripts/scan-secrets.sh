#!/usr/bin/env bash
set -euo pipefail

if command -v gitleaks >/dev/null 2>&1; then
  echo "run: gitleaks detect --source . --no-git"
  gitleaks detect --source . --no-git
  exit 0
fi

if command -v trufflehog >/dev/null 2>&1; then
  echo "run: trufflehog filesystem ."
  trufflehog filesystem .
  exit 0
fi

echo "warn: gitleaks or trufflehog not installed; skipping secret scan" >&2
