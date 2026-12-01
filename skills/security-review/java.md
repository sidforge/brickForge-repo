# Java checklist (DRAFT). Heuristics, not proof.

1. **Logs.** No request bodies, whole objects, headers, SSN or account numbers. Ids and statuses only. Heuristic: search new `log.` lines for `body`, `request`, `toString`, `accountNumber`, `ssn`.
2. **Errors.** 400 and `ProblemDetail` name fields, never values.
3. **Caller-supplied URLs** (`X-Callback-Url`, `callbackUrl`): allowlist of hosts; scheme http or https only; parse with `java.net.URI` and compare the host exactly. Reject `startsWith` and `contains` matching, userinfo tricks (`localhost@evil.com`), and redirects followed. Known repo risk: the callback URL is taken from the caller.
4. **Outbound HTTP.** Timeouts set; TLS verification never disabled; failure never treated as approval.
5. **Secrets.** None in `.env`, `application.yml`, tests or fixtures. Local placeholders only.
6. **Injection.** SQL built by string concatenation (use parameters); `Runtime.exec`/`ProcessBuilder` with input; script or expression engines with input; file paths built from input.
7. **Deserialization.** `ObjectInputStream` on untrusted data; Jackson default typing.
8. **Races.** Check-then-act on idempotency or status; prefer an atomic operation or a database constraint.
9. **Actuator and docs endpoints.** Only what is needed is exposed. (Auth is external per guardrails; confirm what is exposed.)
10. **CORS.** No wildcard origin together with credentials.
11. **Randomness and crypto.** `SecureRandom` for tokens; no MD5 or SHA-1 for secrets. Encryption at rest is an open decision: do not pick one.
12. **Dependencies.** New or changed dependency noted; known issues checked if a checker is configured (VERIFY). Boot 4.1.1 was chosen from metadata.
