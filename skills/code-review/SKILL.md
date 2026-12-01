---
name: code-review
description: Use when a brick is built and before the human review. Checks the diff against the brick file, guardrails, preserved behavior and the working principles, and reports PASS, FAIL or UNKNOWN per item. Never approves. Security is left to security-review.
---

# code-review (DRAFT)

Read-only. Inputs: the diff and the brick file. Do not read the repo.

## Check each item. Answer PASS, FAIL or UNKNOWN, with file and line.
1. **Scope:** every changed file is inside `Touches:`. List any outside it.
2. **Plan:** the change matches the approved plan; list anything unplanned.
3. **Done when:** met, with pasted evidence in the brick file.
4. **Preserve:** for Enhance, Customize, Fix: the baseline (critical tests covering Touches, not the full suite) was run before and after; behavior listed in `Preserve:` is unchanged; new switches default to old behavior.
5. **Guardrails:** layer boundaries (no screening logic in BaaS services, no ledger or bank logic in kyc or compliance), zero-balance escrow, idempotency, "already exists" is success, callback plus pollable status, one schema per service, no shared event library. Name the rule broken.
6. **Principles:** nothing speculative, no unrelated refactor, no new dependency without approval.
7. **Tests:** critical only, about 3 to 8 per service; each new test names the risk rule it covers; none for getters, plain mapping or wiring; no coverage gate. List any test that covers no rule.
8. **Documentation:** new or changed classes, public methods, non-obvious conditions, switches and config properties are documented as `code-documentation` requires (why not what, within its length limits). List any comment that only repeats the code.
9. **Record:** brick file and dashboard row agree; status wording matches what was run; `Not run:` is present and specific.

## Output
A table: item, result, evidence. Then one line: `CODE REVIEW: PASS` or `CODE REVIEW: FAIL`. Then what you could not check. Do not approve. The human decides.
Security findings belong to `security-review`; do not repeat them here.
