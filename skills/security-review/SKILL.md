---
name: security-review
description: Use at brick close, or when a change adds an input, a secret, personal data, an outbound call, or a dependency. Picks the language checklist from the changed files, runs the available checks, records findings with a decision. A first pass, not a security review.
---

# security-review (DRAFT, untested)

A scanner or this checklist is a first check. Humans own security decisions. Inherits `guardrails-core.md` rules 9 to 12.

## Steps
1. List the changed files. Choose the checklist: `.java` or `pom.xml` -> `java.md`; `.py` -> `python.md`; `.jsx` or `.tsx` -> `react.md`; other `.js`/`.ts` or `package.json` -> `node.md`. Load only what applies.
2. Run only checks that are installed and approved. Do not install anything. (VERIFY which tools exist: secrets scan, dependency check.) A check that cannot run goes under `Not run:`.
3. Work through the checklist on the diff only.
4. Paste real command output into the brick file `Security check`.
5. Record each finding: id, severity, file and line, and a decision: fix, accept (with reason), or defer. Do not decide accept or defer yourself; propose and mark it for the human.

## Output
Findings table, `Not run:` list, and the line `SECURITY REVIEW: findings <n>, decisions pending <n>`. Never write "secure" or "clean" about code you did not check.
