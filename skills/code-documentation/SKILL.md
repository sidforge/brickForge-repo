---
name: code-documentation
description: Use after the code works and before review, on every brick that adds or changes code. Produces thorough code-level documentation for every class, method, field, branch, config property and test in the changed files: purpose, behavior, flow position, failure and async behavior, invariants, and how to extend. Detailed, not minimal.
---

# code-documentation (DRAFT v2, untested)

Goal: a new developer reading only the changed files understands what each piece is, why it exists, how it behaves on success and failure, who calls it, what it calls, and how to change it safely. Documentation is a deliverable of the brick, not a nicety. Inherits the guardrails; if they conflict, they win.

## Scope
Every file in the brick's `Touches:`: document all code you added or changed, including private members. Do not reformat neighbours. Never delete a comment you were not asked to change. No commented-out code.

## Seven levels (apply every one that fits)
1. **Package** (`package-info.java`, new packages only). 3 to 6 lines: responsibility, the layer it belongs to (PP layer vs BaaS layer), what must not live here.
2. **Class, record, interface, enum.** Javadoc, 4 to 8 lines: purpose; position in the flow (called by, calls, `@see` both); state it owns and its lifecycle (in-memory now, DB later); thread-safety; the extension point if it is one. For enums, one line per constant: when the state is entered and what leaves it.
3. **Every method, public and private.** Javadoc: behavior in plain terms; side effects (outbound calls, callbacks, state changes, logs with PII rules); idempotency and retry behavior; `@param` with allowed values and units; `@return`; `@throws` with the condition and resulting HTTP status. Endpoints list every status code and when it occurs, plus the header or body fields that matter (`request_key`, `program_guid`, `X-Callback-Url`).
4. **Fields, constants, DTO and record components.** One line each: meaning, unit, nullability, who sets it, constraint. Never the value of personal data.
5. **Branches and guards.** A comment above every `if`, `switch`, `catch`, loop with a break, ternary with a business rule, and early return: the rule it enforces and what happens on each side. Config switches name the property, default and effect when off. Guards for money, idempotency, PII or ordering state the invariant.
6. **Async and failure behavior** (this project's core risk). For every call that is async, fire-and-forget or callback-based: who calls back, on which endpoint, the timeout and where it is configured, what status the entity takes on success, failure and timeout, and what is lost if the callback never comes. For every `catch`: what is swallowed, what is logged, what the caller sees.
7. **Config and tests.** Each `application.yml` property and `@ConfigurationProperties` field: meaning, unit, default, allowed values, and ordering constraints (account 60 s > compliance 30 s > kyc 10 s). Each test: one line for the scenario, one for the guardrail or risk it proves, and the expected outcome in words.

Also, when the brick adds an extension point or a new flow step: add or update the matching section in `docs/` (3-step how-to-extend, files that change, test that proves it), plus a short sequence description (caller → callee, status after each hop).

## Quality bar
- Detail is wanted. Describe behavior, not only intent: a reader should not have to open the callee to learn what a call does.
- Still no noise: no comment that only repeats the identifier (`/** Gets the id. */`). If you cannot add behavior, a constraint, a reason or a consequence, say nothing.
- Use the project's terms. State what is true now; update comments when code under them changes.
- No secrets, hosts, tokens, personal data or real values in comments or examples. No TODO without an owner.
- No line cap on comment density. Cut only comments that repeat the code word for word.

## Self-check (all must pass before review)
1. Every class, method (including private), field, enum constant and test in changed files has documentation.
2. Every async hop and every `catch` is described per level 6.
3. Every new config property is described per level 7.
4. A newcomer can state from the file alone: purpose, failure behavior, how to extend. If not, add the missing text.
5. Run `mvn -q -pl <module> -am javadoc:javadoc` (or the module's doc check); no new warnings for missing or malformed Javadoc.

## Example (levels 3, 5, 6 together)
```java
/**
 * Starts screening for an account request and returns immediately with SCREENING.
 * Calls compliance with X-Callback-Url set; compliance answers 202 and later calls
 * POST /accounts/{id}/screening-callback. Retried calls with the same request_key
 * return the stored result and do not call compliance again.
 *
 * @param req validated request; request_key is the idempotency key, program_guid selects config
 * @return account in status SCREENING, never null
 * @throws ComplianceUnavailableException compliance did not accept the call; mapped to 503,
 *         account stays RECEIVED so the caller may retry with the same request_key
 */
Account startScreening(AccountRequest req) {
    // Replay safety: same request_key means same account; skip the outbound call.
    if (store.existsByRequestKey(req.requestKey())) { return store.byRequestKey(req.requestKey()); }

    // compliance.enabled=false (default true): bypass screening, mark SCREENED with a bypass
    // detail, log WARN. Isolated local tests only.
    if (!props.isEnabled()) { return markScreenedBypass(req); }
    ...
}
```
More examples: `examples.md` (read only when unsure).

## At the end
Report: files documented, items added per level, any file where a level did not apply and why, the javadoc check result, and anything not run.
