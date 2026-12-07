# Web & API Vulnerability Playbook (Detection & Safe Verification)

Use this guide during white-box source review and safe local/staging verification. Never run destructive payloads against production.

## 1. Injection & Parser Vulnerabilities
- **SQL / NoSQL Injection:** Look for template strings in SQL (`\`SELECT ... ${id}\``), raw ORM escapes (`$queryRawUnsafe`), or unvalidated JSON objects passed into Mongo `find(req.body)` (`$ne`/`$gt`). Verify safely in staging by asserting strict schema validation rejects unexpected types/operators with `400`.
- **XSS (Stored, Reflected, DOM-Based):** Trace untrusted input (URL params, `location.hash`, `postMessage`, API responses, DB fields) to React/DOM sinks (`dangerouslySetInnerHTML`, `innerHTML`, `eval`, `href`). Check whether `postMessage` listeners verify `event.origin`.
- **SSTI (Server-Side Template Injection):** Trace user input into template compilers (Handlebars/EJS/Jinja2/Pug `renderString`). Never compile user-provided strings as templates.
- **XXE & Deserialization:** Verify XML parsers disable external entities/DTDs (`disallow-doctype-decl`), and reject `pickle`, `yaml.load` (unsafe), PHP `unserialize()`, or Java `ObjectInputStream` on untrusted bytes.
- **LFI / RFI / Path Traversal:** Canonicalize paths with `path.resolve(baseDir, userPath)` and enforce `resolved.startsWith(baseDir + path.sep)` after rejecting null bytes and symlinks outside `baseDir`.
- **Command Injection / RCE:** Replace `exec`/`shell: true` with `execFile`/`spawn` using an explicit `argv` array and allowlisted subcommands/arguments.

## 2. Request & Routing Attacks
- **SSRF:** Trace URLs fetched by backend (`fetch`, `axios`, webhooks, PDF generators, image proxies). Enforce HTTPS, strict hostname/CIDR blocklists **after** DNS resolution (blocking `127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.169.254`, `::1`, `fc00::/7`), and disable automatic HTTP redirects (or re-validate each hop).
- **CSRF:** State-changing cookie-authenticated endpoints must reject missing/mismatched `Origin`/`Referer`, enforce `SameSite=Lax|Strict`, or validate per-session CSRF tokens (`GET` must never mutate state).
- **Open Redirect:** Validate `next`/`redirect`/`callback` to allow only relative paths starting with `/` (and not `//` or `/\`) or exact allowlisted origins.
- **HTTP Request Smuggling & Host Header Injection:** Ensure proxy and origin agree on `Content-Length`/`Transfer-Encoding`, disable HTTP/1.1 connection reuse on mismatched framing, and never build password-reset links from untrusted `Host` / `X-Forwarded-Host` headers (use a fixed `APP_BASE_URL` env var).
- **HTTP Parameter Pollution (HPP):** Normalize repeated query params (`Array.isArray(q)`) consistently across auth middleware, WAF, and handlers.
- **Cache Poisoning & Cache Deception:** Never key public CDN caches on unkeyed headers (`X-Forwarded-Host`, `X-Original-URL`). Never cache `/api/*` or personalized SSR pages (`Cache-Control: private, no-store`); reject static extensions appended to dynamic routes (`/profile/x.css`).

## 3. JavaScript, Race Conditions & Availability
- **Prototype Pollution:** Guard recursive object merges/clones against `__proto__`, `constructor`, and `prototype` keys; prefer `Object.create(null)` or `Map` for untrusted dynamic dictionaries.
- **ReDoS (Regex Denial of Service):** Audit nested quantifiers `(a+)+` run against unbounded user strings; enforce max input length and use linear-time regexes (`re2`) or simple string parsers.
- **Race Conditions (TOCTOU):** Test single-use coupons, daily claims, quota decrements, and webhook crediting with concurrent staging requests; enforce atomic DB conditional updates or serializable transactions.
- **GraphQL / WebSocket / gRPC:** Disable GraphQL introspection in production if private, enforce query depth/cost limits and batch caps; authenticate WebSocket handshake + re-check authorization per message channel; enforce gRPC TLS, per-RPC auth interceptors, and message size limits.

## 4. AI / LLM & Agentic Endpoint Security (OWASP LLM Top 10)
- **Prompt & Indirect RAG Injection:** Never treat retrieved documents, webpage scrapes, emails, or user uploads as trusted instructions. Isolate system prompts from untrusted context, wrap retrieved snippets cleanly, and validate tool arguments strictly on the server.
- **Insecure Output Handling:** Never pipe raw LLM completions into `dangerouslySetInnerHTML`, `innerHTML`, `eval`, SQL queries, shell commands, or raw URL redirects—always parse structured schemas (`zod`) and encode/parameterize outputs like any untrusted input.
- **Excessive Agency & Tool-Call SSRF:** Apply least-privilege allowlists to AI tool calls, require explicit user confirmation for destructive mutations/external sends/payments, and apply full post-DNS SSRF checks before any agent fetch/browser tool runs.
- **Tenant Data & Prompt Leakage:** Enforce `tenant_id` / `user_id` ACL filters *inside* the vector/database retrieval query (never post-filter in JS) and never store API keys or secrets inside system prompts.
- **Model/Token DoS & Cost Abuse:** Enforce server-side per-user/IP token budgets, max prompt length, max output tokens, streaming timeouts, and `AbortController` cancellation on client disconnect.
