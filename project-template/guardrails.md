# guardrails.md: hard rules for baas-platform

Inherits `guardrails-core.md` (process, truthfulness, scope, data and security, reliability, dependencies, tests). This file only adds or tightens. Sources: `CLAUDE.md`, `context.md`, `tech-stack.md`. If a task needs to break a rule, stop and ask; do not work around it.

## Layer boundaries
- **Payment Processor layer** (`kyc-service`, `compliance-service`) owns screening (CIP/OFAC), document custody and authorization. **BaaS layer** (`account`, `ledger`, `bank-adapter`, `security`) owns external-account verification, escrow opening, ledger.
- No screening logic in BaaS-layer services. No ledger or bank-connectivity logic in Payment-Processor-layer services. Do not merge the two groups.
- No direct contact with DSC-CRM. BaaS services act only after authorization has already been granted.
- No reason-code (RSN-*) translation, no signed-document custody.

## Money and ledger
- Escrow accounts always open with a **zero balance**. No funds move during account creation.
- Ledger writes are double-entry and must pass the validator. No unbalanced entry is ever persisted.
- **Never cache ledger balance reads in Redis** until an invalidation design exists.
- `ledger-service` uses only `ledger-db`. No other service reads it.

## Idempotency and retries (adds to core 13)
- Every write carries or derives an idempotency key. Idempotency is per service (own table + interceptor), in `account`, `ledger`, `bank-adapter`.
- **"Already exists" is success.** Return the existing result. Never create a second account or entry.
- **Never blindly retry open-account.** On lost or timed-out response, check status with the derived key first.
- Retry after temporary error: up to 5 attempts, backoff 1, 2, 4, 8, 16 minutes.

## External account verification
- Order: instant check first; micro-deposits or prenote only if inconclusive. Never skip to prenote untried.
- A **Failed** instant check is never retried with another method; report it.
- Micro-deposits: max 3 attempts / 10 days. Prenote: valid if no return/NOC in 3 banking days. A returned prenote blocks the external account.
- Partner-bank decline at opening: report it, no automatic retry, do not forward the detailed reason upstream.

## Status and callbacks
- Support **both** callback (push) and a pollable status endpoint (pull). Never callback-only.
- Expect retried calls after an outage. Silence is not a signal to change behavior.

## Sensitive data (adds to core 9, 10)
- SSNs and account numbers: encrypted at rest, tokenized where possible, **masked in every log, response and error message**.
- `.env` holds local placeholders only.
- Secrets management and API security library are undecided (`tech-missing.md`): do not assume an answer.

## Data and events
- One schema per service on `baas-db`; no cross-schema queries. Ledger on its own DB.
- No shared event-contract library (`baas-events` is forbidden). Each service keeps local copies of events it publishes or consumes.
- Kafka schema format (Avro vs Protobuf) is undecided: do not pick one.

## Architecture
- No API gateway, auth or rate limiting inside this repo (external).
- Bank integrations are plain packages under `bank-adapter-service/adapter/`, not an SPI module.
- No ArchUnit, no hexagonal layering.
- `.claude/` is allowed for project skills, agents and hooks. It holds no secrets, hooks are reviewed like code, and skills or agents may not override this file.
- Do not assume answers to open decisions in `CLAUDE.md` ("Open decisions").

## Dependencies and versions (adds to core 15)
- One shared version (`1.0.0-SNAPSHOT`). No module is versioned or released alone.
- Redis (not Valkey) is the cache. Compose pins `redis:7.2` (last BSD line); changing it is a legal decision.
- Kafka stays 3.8.x with ZooKeeper until a deliberate KRaft migration.

## Testing (adds to core 16)
- Critical tests only, see `SKILL.md` section 2: 3 to 8 per service, no coverage gates, no test-per-method.
