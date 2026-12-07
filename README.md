# Security Audit Engineer — Full-Stack AppSec, API, Payment & LLM Audit Skill

[![Agent Skill](https://img.shields.io/badge/Agent_Skill-SKILL.md-2563EB?style=for-the-badge&logo=github&logoColor=white)](#table-of-contents)
[![Standards](https://img.shields.io/badge/OWASP-Top_10_%7C_API_%7C_LLM_%7C_CVSS_4.0-DC2626?style=for-the-badge)](#what-this-skill-covers)
[![Tooling](https://img.shields.io/badge/Scanners-REA_%7C_Semgrep_%7C_Trivy_%7C_Gitleaks-0F172A?style=for-the-badge)](#complete-setup-guide-rea--sast--mcp)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](LICENSE)
[![Telegram Community](https://img.shields.io/badge/Telegram-devcommunityx-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/devcommunityx)

> **Elite Full-Stack Application Security & Penetration Testing Skill for AI Coding Agents.**  
> Turns Claude Code, Antigravity, Cursor, and Codex into an evidence-only AppSec auditor: STRIDE/PASTA threat modeling, OWASP Top 10 / API Top 10 / LLM Top 10 audits, safe local PoCs, atomic root-cause remediation, regression tests, and CVSS 4.0 reporting—powered by **Semgrep, Trivy, Gitleaks, OSV-Scanner, Chrome DevTools MCP, and REA (`rea-agents`)**.

---

## 1-Click Install (`npx`)

> **Instant skill install** via `npx`, or run the **1-Click Full Setup** right below to also auto-install **REA + Semgrep + Trivy + Gitleaks + OSV-Scanner + Chrome DevTools MCP**.

```bash
# 1-Click Skill Install (Global — All Detected AI Agents)
npx -y skills add enzosrs/security-audit-skill -g -y

# Or install into the current project workspace only
npx -y skills add enzosrs/security-audit-skill -y
```

**1-Click Full Windows Setup (Skill + REA + Security Scanners + MCPs):**
```powershell
git clone --depth 1 https://github.com/enzosrs/security-audit-skill.git "$env:TEMP\security-audit-skill"; powershell -ExecutionPolicy Bypass -File "$env:TEMP\security-audit-skill\scripts\setup.ps1"
```

---

## Table of Contents

- [1-Click Install (`npx`)](#1-click-install-npx)
- [Why Use Security Audit Engineer?](#why-use-security-audit-engineer)
- [How It Works (4-Phase AppSec Pipeline)](#how-it-works-4-phase-appsec-pipeline)
- [What Can This Skill Do?](#what-can-this-skill-do)
- [Supported AI Agents](#supported-ai-agents)
- [What This Skill Covers](#what-this-skill-covers)
- [Quick Start & Installation (`add-skill`)](#quick-start-and-installation-add-skill)
- [Complete Setup Guide (REA + SAST + MCP)](#complete-setup-guide-rea--sast--mcp)
- [Usage Guide & Prompt Cookbook](#usage-guide-and-prompt-cookbook)
- [Frequently Asked Questions (FAQ)](#frequently-asked-questions-faq)
- [Repository Structure](#repository-structure)
- [Contributing, Community & License](#contributing-community-and-license)

---

## Why Use Security Audit Engineer?

Generic LLM security prompts hallucinate vulnerabilities, report theoretical guesses without proof, break features while patching, and miss race conditions or bundled JS exposures.

| Audit Dimension | Generic AI Security Prompt | With `security-audit-engineer` |
| :--- | :--- | :--- |
| **Evidence Standard** | Theoretical guesses & false positives | **Evidence-Only (`Confirmed` vs `Potential` vs `False Positive`)** |
| **Attack Coverage** | Basic XSS/SQLi mentions | **IDOR/BOLA, BFLA, TOCTOU Races, Payment Replay, SSRF, CSP, OWASP LLM Top 10** |
| **Client & Bundle Audit** | Ignores compiled production bundles | **REA Bundle Reconstruction + Chrome DevTools Runtime Checks** |
| **Fix Quality** | Band-aid regex blocks that get bypassed | **Atomic DB Transactions, Server-Authority Authz & Schema Validation** |
| **Verification** | Stops after printing findings | **Automated Before/After Security Regression Tests (`401`/`403`/`400`)** |
| **Report Flexibility** | Heavy report for tiny fixes | **Concise PoC + Fix Mode OR Full CVSS 4.0 + CWE Formal Report** |

---

## How It Works (4-Phase AppSec Pipeline)

```text
Phase 1: Threat Model & Attack Surface Mapping (STRIDE / PASTA / LINDDUN)
      │  Trace crown jewels: Auth, Sessions, Payment Ledgers, Quotas, PII, Secrets
      ▼
Phase 2: Deep Code, Config & Runtime Audit
      │  Run Semgrep + Gitleaks + Trivy + OSV-Scanner + Chrome DevTools + REA
      ▼
Phase 3: Root-Cause Remediation (Preserve Contracts, Fix Entire Bug Class)
      │  Atomic transactions, parameterized SQL, strict SSRF post-DNS checks, Nonce CSP
      ▼
Phase 4: Before/After Automated Security Verification & Scope-Matched Report
         Assert exploit fails after patch; output CVSS 4.0 / CWE or concise PoC proof
```

### How It Activates & Operates Inside Your Agent
1. **Evidence-Only Gate:** When asked to audit code, APIs, auth, payments, or LLM endpoints, the skill loads `SKILL.md` and forbids unverified claims—every finding must be backed by actual source paths, line numbers, or reproducible PoC output.
2. **Automated Scanner + Bundle Routing:** Combines `semgrep` MCP (SAST taint), `gitleaks` (secrets), `trivy` / `osv-scanner` (CVEs), `chrome-devtools-mcp` (headers/CSP/cookies), and `rea` (compiled JS bundles & runtime capture).
3. **Safe Dual-Environment Execution:** Destructive or state-mutating PoCs run strictly on local/staging test accounts; production verification stays strictly non-destructive.

---

## What Can This Skill Do?

| Security Task | Concrete Deliverables You Get |
| :--- | :--- |
| **Full-Stack Source & API Audit** | Threat model (`STRIDE`/`PASTA`) + file-by-file trace catching **IDOR/BOLA, BFLA, Auth/JWT flaws, Mass Assignment, SQLi/NoSQLi, XSS, CSRF, SSRF, Open Redirect, Path Traversal**. |
| **Payment & Race Condition Auditing** | Concurrency stress scripts testing TOCTOU double-spend/coupons, webhook HMAC & replay checks, and atomic PostgreSQL/ledger fixes. |
| **AI / LLM & RAG Endpoint Security** | Audits against **OWASP LLM Top 10**: direct & indirect RAG prompt injection, tenant ACL vector leaks, unsafe tool-call SSRF, output XSS, and token-cost DoS. |
| **Live Headers, CSP & Bundle Inspection** | Inspects `CSP`, `HSTS`, `HttpOnly`/`SameSite` cookies, CORS origin reflection, exposed source maps, and compiled client JS secrets via DevTools + REA. |
| **Code-Level Root-Cause Remediation** | Writes actual parameterized queries, centralized server-side ownership checks, `zod` boundary validation, and nonce CSP—not band-aid regexes. |
| **Before/After Regression Tests & CVSS 4.0** | Automated tests (`401`/`403`/`400`) proving vulnerabilities fail before and pass after fix, with `CVSS 4.0` + `CWE` reports (or concise mode for quick fixes). |

---

## Supported AI Agents

- **Antigravity IDE / CLI (`~/.agents/skills`)**
- **Claude Code (`~/.claude/skills`)**
- **OpenAI Codex (`~/.codex/skills`)**
- **Cursor IDE (`~/.cursor/skills`)**
- **Windsurf / OpenCode / GitHub Copilot CLI**

---

## What This Skill Covers

- **Authentication & Authorization:** Broken Object Level Authorization (IDOR/BOLA), Broken Function Level Authorization (BFLA), JWT `alg` confusion, refresh-token reuse, OAuth state/PKCE, CSRF, session fixation.
- **Injection & Request Smuggling:** SQLi/NoSQLi, XSS (Stored/Reflected/DOM), SSTI, XXE, Command Injection, Path Traversal, SSRF (post-DNS CIDR validation), Open Redirect, HTTP Request Smuggling, Cache Poisoning/Deception, Prototype Pollution, ReDoS.
- **Payments & Business Logic:** Double-spend TOCTOU races, unverified redirect status params, webhook replay/HMAC failures, negative amounts, floating-point money drift.
- **AI / LLM & RAG Security (OWASP LLM Top 10):** Direct & Indirect RAG Prompt Injection, Tenant Vector ACL leaks, Insecure LLM Output Handling (XSS/SQLi/RCE), Tool-Call SSRF/Excessive Agency, System Prompt/Secret leakage, Token/Cost DoS.
- **Browser, Bundle & Edge Security:** Security headers (`CSP`, `HSTS`, `X-Frame-Options`, `Permissions-Policy`), `HttpOnly`/`SameSite` cookies, exposed sourcemaps, client secrets in bundles (`rea`).

---

## Quick Start & Installation (`add-skill`)

### Option 1: Install via Skills CLI (Recommended)

```bash
# Install into your active project workspace
npx skills add enzosrs/security-audit-skill

# Or install globally across all projects and agents
npx skills add enzosrs/security-audit-skill --global
```

### Option 2: Manual Git Clone

| Agent / Environment | Installation Path |
| :--- | :--- |
| **Antigravity / Universal (`.agents`)** | `~/.agents/skills/security-audit-engineer` (`%USERPROFILE%\.agents\skills\security-audit-engineer`) |
| **Claude Code** | `~/.claude/skills/security-audit-engineer` |
| **Cursor** | `~/.cursor/skills/security-audit-engineer` |
| **OpenAI Codex** | `~/.codex/skills/security-audit-engineer` |

```bash
git clone https://github.com/enzosrs/security-audit-skill.git ~/.agents/skills/security-audit-engineer
```

---

## Complete Setup Guide (REA + SAST + MCP)

Works immediately on source code, and unlocks full **compiled JS bundle auditing, live browser inspection, SAST taint scanning, secret hunting, and CVE checks** when you complete setup below.

### Automated One-Command Windows Setup (`setup.ps1`)

Want everything installed and registered automatically? Clone the repo and run `setup.ps1`—it installs the skill to `~/.agents/skills` (and detected agents), installs **Trivy, Gitleaks, OSV-Scanner, uv, and Semgrep**, configures **REA + Semgrep + Chrome DevTools MCPs** (backing up `mcp_config.json`), and verifies all tools:

```powershell
git clone https://github.com/enzosrs/security-audit-skill.git
cd security-audit-skill
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```
*(Optional flags: `-DryRun`, `-SkipRea`, `-SkipTools`, `-AllClients`.)*

---

### Manual Step-by-Step Setup

### Step 1: Set Up REA (`rea-agents`) for Bundle, Runtime & Binary Audits

`security-audit-engineer` integrates with **REA** (`rea-agents`) to extract production JS endpoints, compare live bundles against source, inspect Electron fuses, and audit packaged apps. *(Configure `rea-agents` locally inside your environment—you do not need to publish REA as a separate repository.)*

1. **Install Node.js `v22+` / `v24+`** (and Java 21+ JDK only if analyzing Android APK/JEB artifacts).
2. **Install `rea-agents` globally (adds permanent `rea` CLI & prevents temporary cache drift):**
   ```bash
   npm install -g rea-agents@latest
   ```
3. **Preview & run REA setup:**
   ```bash
   # Preview config & skill registration safely first
   rea setup --dry-run --json

   # Apply setup for your client (antigravity, claude-code, codex, cursor)
   rea setup --yes
   ```
4. **Verify REA MCP health:**
   ```bash
   rea doctor --client antigravity --json
   ```
5. **Zero-MCP CLI Fallback (if you skip MCP registration):**
   ```bash
   npx -y rea-agents@7.0.0 analyze-javascript-application /absolute/path/to/app --json
   ```

### Step 2: Install Local SAST, Secret & Supply-Chain Scanners

**Windows (`winget` + `uv`):**
```powershell
winget install -e --id AquaSecurity.Trivy
winget install -e --id Gitleaks.Gitleaks
winget install -e --id Google.OSVScanner
winget install -e --id astral-sh.uv

# Install Semgrep + Semgrep MCP
uv tool install semgrep
```

**macOS / Linux:**
```bash
brew install semgrep trivy gitleaks osv-scanner
```

### Step 3: Register MCP Servers (`semgrep`, `chrome-devtools-mcp`, `rea`)

Add to `%USERPROFILE%\.gemini\config\mcp_config.json` (Antigravity) or your client's `.mcp.json`:

```json
{
  "mcpServers": {
    "semgrep": {
      "command": "semgrep",
      "args": ["mcp", "-t", "stdio"]
    },
    "chrome-devtools-mcp": {
      "command": "npx",
      "args": ["-y", "chrome-devtools-mcp@latest"]
    },
    "rea": {
      "command": "npx",
      "args": ["-y", "rea-agents@latest", "mcp"]
    }
  }
}
```
*(Windows note: use exact absolute paths such as `C:\\Users\\<USER>\\.local\\bin\\semgrep.exe` if your client doesn't inherit user `PATH`.)*

### Step 4: Verify Your Environment

Run the bundled verification script (PowerShell):
```powershell
.\scripts\verify-tools.ps1
```

---

## Usage Guide & Prompt Cookbook

```text
1. Full-Stack Web + API Audit & Auto-Remediation:
"Use security-audit-engineer to audit our Next.js + Node/Postgres app with Semgrep, Gitleaks, and Trivy. Reproduce IDOR, auth bypass, CSRF, and payment race conditions in staging tests, patch root causes, and verify before/after."

2. AI / RAG Endpoint Audit (OWASP LLM Top 10):
"Audit /api/assistant for indirect prompt injection, tenant RAG data isolation, tool-call SSRF, insecure output XSS, and per-user token limits."

3. Non-Destructive Live Production Check:
"Using chrome-devtools-mcp, verify production HTTP security headers, CSP directives, cookie flags (HttpOnly/Secure/SameSite), and exposed source maps non-destructively."
```

---

## Frequently Asked Questions (FAQ)

#### Q1: Is it safe to run this skill against production apps?
**Yes, under strict rules.** State-mutating PoCs, fuzzing, and exploit reproduction run strictly against authorized local/staging environments using synthetic test accounts. Production verification is strictly non-destructive (headers, CSP, TLS, public responses).

#### Q2: Why does this skill include REA setup instead of a separate REA repo?
REA (`rea-agents`) powers bundle/runtime/Electron/APK inspection when source code isn't enough. Including its exact setup right here keeps everything self-contained inside the 4 core skills.

#### Q3: Does it also fix the bugs it finds?
**Yes.** Phase 3 implements production-grade patches (atomic queries, middleware authz, schema validation, CSP) and Phase 4 re-runs tests to confirm remediation.

---

## Repository Structure

```text
security-audit-engineer/
├── SKILL.md                                     # Non-negotiable rules, 4-phase AppSec workflow & routing
├── README.md                                    # Install, REA + SAST/MCP setup & cookbook
├── LICENSE                                      # MIT License
├── .gitignore
├── scripts/
│   ├── setup.ps1                                # Automated skill + scanners + REA + MCP installer
│   └── verify-tools.ps1                         # Cross-tool CLI + REA health preflight script
└── references/
    ├── audit-checklist.md                       # Full-stack OWASP Top 10, API, Auth, DB, Cloud, Payments
    ├── methodologies-tools-reporting.md         # STRIDE/PASTA/LINDDUN, tool routing & CVSS 4.0 reports
    ├── remediation-patterns.md                  # Atomic transactions, SSRF, CSP, authz & webhook patterns
    └── web-api-vuln-playbook.md                 # Injection, SSRF, Smuggling, TOCTOU & OWASP LLM Top 10
```

---

## Contributing, Community & License

- **Contribute:** Pull requests adding new Semgrep rules, cloud/K8s hardening guides, or compliance checklists are welcome!
- **Developer Community:** Join fellow builders & security engineers on Telegram: [t.me/devcommunityx](https://t.me/devcommunityx)
- **Author:** [enzosrs](https://github.com/enzosrs)
- **License:** [MIT License](LICENSE) — free for personal and commercial use.

### Star the Repository
If **Security Audit Engineer** caught real vulnerabilities before production, please **Star this repository** on GitHub!
