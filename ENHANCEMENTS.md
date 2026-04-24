# ENHANCEMENTS.md — Sharon-Needles fork of subfinder

## Overview

This fork adds a dangling CNAME detection wrapper on top of the upstream subfinder tool. No Go source files were modified — all changes are additive.

---

## subfinder-social.sh

**File**: `subfinder-social.sh`

**Purpose**: Combines passive subdomain enumeration (subfinder) with immediate CNAME dangling detection (dig). Produces a list of subdomains and flags any that have a CNAME record pointing to an unresolvable (NXDOMAIN) target — the primary signal for subdomain takeover candidates.

**Usage**:
```bash
chmod +x subfinder-social.sh
./subfinder-social.sh -d example.com
./subfinder-social.sh -d example.com -o subs.txt
```

**Example output**:
```
[*] Enumerating subdomains for example.com...
[*] Checking for dangling CNAMEs...
[TAKEOVER] old.example.com -> something.s3.amazonaws.com. (NXDOMAIN - DANGLING)
[*] Subdomains saved to subs.txt
```

**Why this matters**: Dangling CNAMEs are the prerequisite for subdomain takeover. This wrapper automates the two-step process — enumerate subdomains, then check each one for CNAME records that point nowhere. Any `[TAKEOVER]` line is a candidate worth investigating further (claim the CNAME target and host a proof page before reporting).

**Integration with social.sh**: social.sh phase 9 manually enumerates subdomains and checks for takeover signals. `subfinder-social.sh` can be dropped in as a faster, more complete alternative for the CNAME dangling step.

---

## Documentation Added

- `CLAUDE.md` — build instructions, common flags, API key setup, architecture overview, integration notes
- `ENHANCEMENTS.md` — this file

---

## What Was NOT Changed

- No Go source files modified
- No dependency changes (`go.mod` / `go.sum` untouched)
- No breaking changes to existing CLI interface
- Upstream subfinder functionality fully preserved
