#!/usr/bin/env bash
# subfinder-social — find subdomains then flag dangling CNAMEs for takeover testing
# Usage: subfinder-social.sh -d example.com [-o output.txt]
set -euo pipefail

DOMAIN=""
OUT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -d) DOMAIN="$2"; shift 2 ;;
    -o) OUT="$2"; shift 2 ;;
    *) shift ;;
  esac
done

[[ -z "$DOMAIN" ]] && echo "Usage: $0 -d domain.com [-o output.txt]" && exit 1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="${SCRIPT_DIR}/subfinder"
[[ ! -f "$BIN" ]] && BIN="$(command -v subfinder 2>/dev/null || true)"
[[ -z "$BIN" ]] && echo "[!] subfinder binary not found" && exit 1

echo "[*] Enumerating subdomains for $DOMAIN..."
SUBS=$("$BIN" -d "$DOMAIN" -silent -all 2>/dev/null)

echo "[*] Checking for dangling CNAMEs..."
while IFS= read -r sub; do
  cname=$(dig +short CNAME "$sub" 2>/dev/null | head -1)
  if [[ -n "$cname" ]]; then
    # Check if CNAME target resolves
    target_ip=$(dig +short A "$cname" 2>/dev/null | head -1)
    if [[ -z "$target_ip" ]]; then
      echo "[TAKEOVER] $sub -> $cname (NXDOMAIN - DANGLING)"
    fi
  fi
done <<< "$SUBS"

if [[ -n "$OUT" ]]; then
  echo "$SUBS" > "$OUT"
  echo "[*] Subdomains saved to $OUT"
fi
