# Defensive Remediation Patterns

## 1. Zero-Trust Auth & Ownership Middleware (Next.js / Node)
```ts
// Derive identity strictly from verified token/session — never from req.body
export async function requireUser(req: Request) {
  const session = await verifySessionCookie(req);
  if (!session) throw new HttpError(401, "Unauthorized");
  return session; // { uid, email, role }
}

// Always bind queries to session.uid
const order = await db.orders.findFirst({
  where: { orderId, uid: session.uid },
});
if (!order) throw new HttpError(404, "Order not found");
```

## 2. Atomic Quota / Balance Consumption (Anti-TOCTOU)
```sql
UPDATE user_quotas
SET remaining = remaining - 1, updated_at = NOW()
WHERE uid = $1 AND remaining > 0
RETURNING remaining;
```
- If 0 rows return, return `403`.
- Enforce `UNIQUE (uid, mode, period_id)` on issued predictions so parallel calls for the same round cannot generate multiple predictions.

## 3. Idempotent Payment Webhook Activation
```sql
BEGIN;
UPDATE payment_orders
SET status = 'VERIFIED', credited = TRUE, verified_at = NOW(), gateway_ref = $2
WHERE order_id = $1 AND credited = FALSE AND expected_amount = $3 AND currency = 'INR'
RETURNING uid, plan_id, quota_grant;
-- Credit user_quotas only if 1 row was returned; otherwise commit as no-op.
COMMIT;
```

## 4. Strict Nonce-Based CSP (Next.js Middleware Pattern)
- Generate per-request cryptographic nonce (`crypto.randomUUID()` -> Base64).
- Set `script-src 'self' 'nonce-<nonce>' 'strict-dynamic' https://challenges.cloudflare.com ...` (no `'unsafe-inline'` or `'unsafe-eval'`).
- Set `object-src 'none'`, `frame-ancestors 'none'`, `base-uri 'self'`, `form-action 'self'`, `X-Content-Type-Options: nosniff`, `X-XSS-Protection: 0`.
- Ensure pages embedding nonces return `Cache-Control: private, no-store` so shared CDN edges never serve stale nonces.

## 5. Exact-Allowlist Redirect & SSRF Guard
```ts
const ALLOWED_GATEWAY_HOSTS = new Set(["checkout.example.com"]);
export function isSafeGatewayUrl(raw: string): boolean {
  try {
    const u = new URL(raw);
    return u.protocol === "https:" && ALLOWED_GATEWAY_HOSTS.has(u.hostname);
  } catch {
    return false;
  }
}
```
