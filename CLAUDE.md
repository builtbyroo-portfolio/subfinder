# CLAUDE.md — subfinder (Sharon-Needles fork)

## What It Does

subfinder is a passive subdomain enumeration tool that discovers valid subdomains for websites using passive online sources. It has a simple, modular architecture and is optimized for speed and reliability.

Key capabilities:
- 40+ passive sources (crtsh, chaos, shodan, virustotal, censys, etc.)
- Supports single domain (`-d`) or domain list (`-dL`) input
- API key support for premium sources via provider config
- Silent/JSON output modes for pipeline integration

## Build

```bash
go build ./cmd/subfinder/
```

Binary lands at `./subfinder` in repo root.

## Common Flags

```bash
# Basic single domain
./subfinder -d example.com

# Silent mode (subdomains only, no banner) — use in scripts
./subfinder -d example.com -silent

# Use all sources (slower, more complete)
./subfinder -d example.com -silent -all

# Save to file
./subfinder -d example.com -silent -all -o output.txt

# Domain list input
./subfinder -dL domains.txt -silent -o output.txt

# Increase threads for speed
./subfinder -d example.com -silent -t 50

# JSON output
./subfinder -d example.com -json -o results.json
```

## API Keys

API keys for premium sources go in `~/.config/subfinder/provider-config.yaml`:

```yaml
virustotal:
  - YOUR_VT_KEY
shodan:
  - YOUR_SHODAN_KEY
censys:
  - YOUR_CENSYS_ID:YOUR_CENSYS_SECRET
github:
  - YOUR_GITHUB_TOKEN
```

Without API keys, subfinder still works using unauthenticated sources (crtsh, etc.) but finds fewer results.

## Integration with social.sh

social.sh phase 9 (subdomain takeover) uses subfinder to build the subdomain list before checking for dangling CNAMEs. This fork includes `subfinder-social.sh` — a wrapper that combines subfinder enumeration with immediate CNAME dangling detection.

```bash
./subfinder-social.sh -d example.com -o subs.txt
```

Output flags any subdomain with a CNAME that resolves to NXDOMAIN — the primary signal for subdomain takeover candidates.

## What Was Changed in This Fork

- Added `subfinder-social.sh` — dangling CNAME detector wrapper
- Added `CLAUDE.md` (this file)
- Added `ENHANCEMENTS.md` — documents fork changes

No Go source files were modified. All additions are additive scripts and documentation.

## Architecture Notes

```
cmd/subfinder/     — CLI entry point (main.go, options parsing)
pkg/subscraping/   — source implementations (one file per source)
pkg/runner/        — orchestration, output, dedup
```

Each passive source implements a `Source` interface. Adding a new source = new file in `pkg/subscraping/sources/`.
