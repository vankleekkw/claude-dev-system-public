---
name: security
description: Security review and guidance — OWASP Top 10, input validation, authentication, secrets management, dependency hygiene. Load when writing auth flows, handling user input, managing secrets, evaluating dependencies, or reviewing code for vulnerabilities.
disable-model-invocation: true
---

# Security — Development Guidance

## OWASP Top 10 (Applied)

**A01 — Broken Access Control**
- Enforce authorization server-side on every request — never trust client-sent role/permission claims
- Default to deny; explicitly grant access
- Check ownership before returning data (`WHERE user_id = :currentUser`)

**A02 — Cryptographic Failures**
- Never store passwords in plain text — use bcrypt, Argon2, or scrypt with appropriate cost factor
- Use HTTPS everywhere; HSTS headers on production
- Don't roll your own crypto — use established libraries

**A03 — Injection**
- Parameterized queries / prepared statements for all database access — no string concatenation into SQL
- Validate and sanitize all user input at the boundary
- For shell commands: avoid entirely if possible; if not, use argument arrays, not shell strings

**A04 — Insecure Design**
- Threat model before building auth flows, payment flows, or admin surfaces
- Apply principle of least privilege to service accounts, API keys, and database users

**A05 — Security Misconfiguration**
- No default credentials, no debug mode in production, no directory listing
- Security headers: `Content-Security-Policy`, `X-Frame-Options`, `X-Content-Type-Options`
- Remove unused features, endpoints, and dependencies

**A06 — Vulnerable Components**
- Regularly audit dependencies (`npm audit`, `pip audit`, `gradle dependencyCheckAnalyze`)
- Pin versions in production; review changelogs before major upgrades
- Remove unused dependencies — every dependency is attack surface

**A07 — Authentication Failures**
- Implement rate limiting and account lockout on login endpoints
- Multi-factor authentication for admin and sensitive actions
- Secure session management: HttpOnly, Secure, SameSite cookies; short session lifetimes

**A08 — Software Integrity Failures**
- Verify checksums/signatures for downloaded artifacts
- Use lockfiles (`package-lock.json`, `Pipfile.lock`) and commit them
- Don't pull dependencies from untrusted or mutable sources

**A09 — Logging Failures**
- Log authentication events, authorization failures, and input validation failures
- Never log passwords, tokens, PII, or full credit card numbers
- Logs should be tamper-resistant and monitored

**A10 — Server-Side Request Forgery (SSRF)**
- Validate and allowlist URLs before making server-initiated HTTP requests
- Block requests to internal IP ranges from user-supplied URLs

---

## Secrets Management

- Never commit secrets to version control — use environment variables or a secrets manager
- Rotate secrets that may have been exposed immediately
- Use `.gitignore` for `.env` files; audit with `git log -S "secret_string"` if suspicious
- Prefer short-lived tokens over long-lived API keys where possible
- Different secrets per environment (dev / staging / prod)

---

## Input Validation Pattern

Validate at the boundary — not deep inside business logic:
1. **Type check** — is this the right data type?
2. **Range/length check** — is it within acceptable bounds?
3. **Format check** — does it match the expected pattern?
4. **Business rule check** — is it valid in context?

Reject early with a clear error. Don't sanitize-and-continue for security-sensitive inputs.

---

## When Reviewing Code for Security

Flag these immediately:
- String concatenation into SQL, shell commands, or HTML output
- Hardcoded credentials or API keys in source
- Missing authorization checks on endpoints
- Unvalidated redirects using user-supplied URLs
- Sensitive data in logs or error messages
- Disabled SSL verification (`verify=False`, `rejectUnauthorized: false`)
