# Methodologies, Tooling & Reporting Standards

## 1. Threat Modeling & Standards Alignment
- **STRIDE:** Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege.
- **PASTA:** Business objectives -> technical scope -> application decomposition -> threat analysis -> vulnerability mapping -> attack path modeling -> risk/impact mitigation.
- **LINDDUN:** Privacy threat modeling (Linkability, Identifiability, Non-repudiation, Detectability, Disclosure of information, Unawareness, Non-compliance).
- **Standards:** Map findings to **CWE**, **OWASP Top 10 / API Top 10 / ASVS**, and score exploitability & impact using **CVSS 4.0**.

## 2. Security Tooling Routing (SAST, DAST, SCA & Runtime)
| Layer | Tools / MCPs | Purpose |
| :--- | :--- | :--- |
| **Static Analysis (SAST & Taint)** | `semgrep` MCP (`semgrep_scan`, `semgrep_scan_with_custom_rule`, `semgrep_findings`), `CodeQL`, `ESLint`, `rea` (`analyze_javascript_application`) | Pattern matching, taint/data-flow tracking, unsafe sinks, auth/validation gaps |
| **Secrets & Dependencies (SCA)** | `Gitleaks`, `Trivy`, `OSV-Scanner`, `npm audit`, `Snyk` | Hardcoded secrets, CVEs in npm/pip/Docker images, IaC misconfigs |
| **Browser & Web Bundles** | `chrome-devtools-mcp`, `rea` (`capture_browser_scenario`, `export_web_scripts`, `analyze_web_bundle`, `compare_source_to_bundle`) | Live DOM/storage inspection, network API discovery, CSP/cookie/header verification |
| **Cloud & Edge** | Cloudflare CLI (`cf` / `wrangler`), AWS/GCP IAM checks, `Orca Security` | Workers, Zero Trust/Access, DNS, cloud posture & IAM review |
| **DAST & Regression Testing** | `Playwright`, `Vitest`/`Jest`, `Supertest`, `OWASP ZAP` / `Burp` (local/staging authorized scope) | Safe reproducible authz/IDOR/race/header regression tests |

## 3. Finding Classification & Reporting Modes

Always preserve classification honesty: distinguish **Verification Status** (`Confirmed Vulnerability`, `Potential Vulnerability`, `Informational Finding`, `False Positive`) and **Remediation Status** (`Fixed`, `Partially Fixed`, `Unresolved`).

- **Targeted Fix Mode:** When the user asks to inspect/fix a specific route or bug, give the classification, affected file/line, safe PoC verification, exact fix applied, and post-fix retest output concisely.
- **Full Audit Report Mode:** For end-to-end codebase/system audits, include the complete structured table per finding:

| Field | Required Details |
| :--- | :--- |
| **Title & ID** | Concise vulnerability name (e.g., `SEC-01: Unauthenticated Status Polling`) |
| **Classification** | `Confirmed Vulnerability` / `Potential Vulnerability` / `Informational Finding` / `False Positive` |
| **Severity & Score** | Critical / High / Medium / Low (`CVSS 4.0` vector/score + `CWE-XXX` + `OWASP Category`) |
| **Affected Location** | Exact file path, line numbers, function/endpoint name |
| **Environment** | Local / Staging / Production (non-destructive observation) |
| **Preconditions & Root Cause** | Exact technical flaw and prerequisites |
| **Safe Repro / Before-Fix Evidence** | Redacted request/response or unit test failure output (no real tokens/PII) |
| **Business Impact** | Realistic financial, data, or availability impact |
| **Fix Applied** | Exact code/config diff implemented |
| **After-Fix Verification & Status** | Re-run test output proving fix (`Fixed` / `Partially Fixed` / `Unresolved`) + residual risk |
