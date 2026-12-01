# guardrails-core.md: generic rules for any brickForge project

Project-independent. No domain terms. A project adds its own `guardrails.md` that inherits this file.
Precedence: a project file may add or tighten a rule here, never relax it. If two rules conflict, the stricter one wins. If a task needs to break a rule, stop and ask; do not work around it.

## Process
1. **No unverified "done".** Do not claim work is done or passing without running the check. State what was not run.
2. **Confirm before destructive or outward actions:** deleting data, pushing, publishing, sending anything external.
3. **Stop and ask** when a task would break a rule or has more than one reading. Name the readings.
4. **One unit of work at a time**, with its own record of scope, evidence and known limits. Review before the next starts.

## Truthfulness
5. **Never invent** components, protocols, decisions or facts the sources do not support. Label statements Defined, Proposed, TBD, Assumption or Approved.
6. **Open decisions stay open.** List them once. Never fill one in silently.

## Scope
7. **Surgical changes.** Touch only what the task needs. Match existing style. Report unrelated problems instead of fixing them.
8. **Simplicity.** Minimum code for the stated goal. No speculative features, config knobs or "for later" code.

## Data and security
9. **No secrets, credentials or real personal data** in the repo, fixtures, logs or errors.
10. **Mask sensitive values** in every log, response and error. Errors name fields, never values.
11. **Validate input at every boundary.** Reject bad input with a clear error that does not echo the input.
12. **Security check at unit close:** secrets scan, unsafe-input review, dependency check. Record each finding with a decision (fix, accept with reason, defer). A scanner pass is a first check, not a security review.

## Reliability
13. **Writes are idempotent.** Before retrying a non-idempotent operation, check its status. Never resend blindly.
14. **Every outbound call has a timeout.** A failure or silence is never treated as success.

## Dependencies and tests
15. **Add a dependency only** when the standard library or an installed dependency cannot do the job. Pin versions.
16. **Few tests, critical ones only:** one per risk rule, not one per method. Add no coverage gate.
