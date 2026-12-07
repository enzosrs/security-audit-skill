# Full-Stack Security Audit Checklist (OWASP, API, Auth, DB, Cloud, Payments)

## 1. Authentication & Session Lifecycle (ASVS V2 / V3)
- [ ] JWT / Firebase / OIDC tokens verified server-side: algorithm allowlist (reject `none` / RS256-vs-HS256 confusion), signature, `exp`, `nbf`, `iss`, `aud`, and revocation check.
- [ ] `uid`, `email`, `tenant_id`, and `role` extracted solely from verified token/session—never from request body or query parameters.
- [ ] Session cookies enforce `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`), explicit `Max-Age`/`Expires`; session ID rotates on login/privilege change (anti-fixation).
- [ ] Refresh tokens use rotation + reuse detection (revoke token family on replay).
- [ ] Password reset, magic links, and OTPs use high-entropy single-use hashed tokens with short TTL, brute-force lockouts, and anti-enumeration responses.
- [ ] MFA/2FA verification cannot be skipped by jumping directly to post-MFA endpoints.

## 2. API Authorization, BOLA/IDOR & Business Logic (OWASP API Top 10)
- [ ] **BOLA / IDOR (API1):** Every object fetch, update, status poll, or delete validates `record.owner_id === session.uid` (and `record.tenant_id === session.tenant_id`).
- [ ] **BFLA (API5):** Admin/internal/moderator endpoints enforce central role/policy middleware—never relying on hidden UI routes.
- [ ] **Mass Assignment (API3):** Request payloads parsed through strict allowlist schemas (Zod/Pydantic/Valibot); `role`, `plan`, `isAdmin`, `credits`, `status` never bound directly from body.
- [ ] **Excessive Data Exposure:** DTO/response projections strip internal fields, hashes, tokens, and other users' metadata.
- [ ] **Entitlement Leaks:** Polling `GET` endpoints never return paid/gated results unless entitlement is verified for that user and item.
- [ ] **Rate Limiting & Resource Bounds (API4):** Per-IP + per-UID rate limits, max request body size, bounded pagination (`limit <= 100`), GraphQL depth/complexity limits.

## 3. Backend & Database Security (Node/Next.js/Express/PHP/FastAPI/SQL/NoSQL/Redis)
- [ ] Parameterized SQL / prepared statements everywhere; dynamic `ORDER BY` / column names strictly allowlisted.
- [ ] NoSQL queries sanitize operator objects (`$ne`, `$gt`, `$where`, `$regex`) via strict primitive type validation.
- [ ] Redis protected with ACL/auth, non-public bind, TLS, and safe key namespacing (no untrusted key interpolation).
- [ ] Least-privilege DB roles (app role cannot `DROP`/`ALTER` or access admin schemas), TLS in transit, encryption at rest for sensitive PII/tokens.
- [ ] Error handlers return generic client messages + opaque `request_id` without stack traces, SQL errors, or internal paths.

## 4. Frontend & Browser Security (React/Next.js/DOM)
- [ ] Zero unescaped HTML/DOM sinks (`dangerouslySetInnerHTML`, `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document.write`, `eval`, `new Function`).
- [ ] JSON-LD `<script>` tags escape `<` as `\u003c`.
- [ ] `href`/`src` URLs validated against `https:`/`http:`/`/` allowlists (blocking `javascript:` and `data:text/html`).
- [ ] Strict **CSP** using cryptographic nonces/hashes (no `'unsafe-inline'` or `'unsafe-eval'` in `script-src`), `object-src 'none'`, `frame-ancestors 'none'`, `base-uri 'self'`, and **Trusted Types** where supported.
- [ ] External scripts use **SRI** (`integrity`) where static; `target="_blank"` links include `rel="noopener noreferrer"`.
- [ ] Production builds disable public `.map` source maps and contain zero hardcoded API secrets or internal admin endpoints.
- [ ] CORS allows explicit trusted origins only—never `*` or arbitrary `Origin` reflection with `Access-Control-Allow-Credentials: true`.

## 5. Payment Gateway & Financial API Integrity
- [ ] **Server-Authoritative Pricing:** Order creation accepts only canonical `planId`/`itemId` and rejects unknown, zero-price, or negative-amount requests.
- [ ] **Order Ownership:** `GET /payment/status` and checkout callbacks verify `order.uid === session.uid`.
- [ ] **Signed Webhooks & Replay Defense:** Verify HMAC/asymmetric webhook signature over raw body, validate timestamp window, and confirm `status === "PAID"`, `amount`, and `currency` via server-to-server API.
- [ ] **Atomic Idempotent Crediting:** Transition `credited: false -> true` inside one DB transaction (`WHERE order_id = $1 AND credited = false`) so concurrent polls/webhooks cannot double-credit.
- [ ] **Atomic Quota/Balance/Payouts & Double-Entry Ledger:** Use single conditional atomic updates (`remaining >= cost`) or `SELECT ... FOR UPDATE`; record immutable debit/credit ledger entries; never activate orders solely from user screenshots or unverified UTR strings.

## 6. Network, Infra & Cloud Security (Nginx/Docker/K8s/AWS/GCP/Azure/Cloudflare)
- [ ] TLS 1.2/1.3 only, HSTS (`max-age=63072000; includeSubDomains; preload`), `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`.
- [ ] Cloud/WAF: Origin server locked down to Cloudflare/LB IPs only (preventing direct-IP WAF bypass); Cloudflare Access/Zero Trust on staging/admin panels.
- [ ] Containers/K8s: Non-root user, read-only rootfs, dropped capabilities, no Docker socket mounts, pinned image digests, NetworkPolicies, Pod Security Standards.
- [ ] IAM & Secrets: Least-privilege IAM roles (no `*:*`), secrets in KMS/Secrets Manager (never `.env` committed to Git), CI/CD pinned actions + OIDC federation instead of static cloud keys.
