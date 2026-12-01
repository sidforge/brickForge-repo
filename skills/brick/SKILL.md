---
name: brick
description: Use when starting, building, reviewing, or closing one unit of work in baas-platform: a new feature, an enhancement or customization of existing code, or a fix. Runs one brick at a time with a plan gate, pasted evidence, a brick file and a dashboard row. Humans approve. This skill never marks work Done.
---

# brick (DRAFT, untested)

brickForge helps build quality code. It is not the product and it decides nothing. Humans approve the plan, review the result and set Done. Inherits `guardrails-core.md`, `guardrails.md`, `SKILL.md`. If this file conflicts with them, they win.

## Use when
One brick = one behavior, one service, one critical test. If the request is bigger (several behaviors or services), stop and use `brick-architecture` first.

## Reference example (read only when unsure of the format)
Format reference: `services/account-service/docs/bricks/brick-A5-async-screening.md` (human: confirm it is still the best example). Read it once, copy the structure and level of detail, never its names, paths or wording. Do not load it every session. A brick file with `Not run:` and `Known limits:` filled in honestly is the standard.

## Change types (set in the brick file)
| Type | Meaning | Extra rule |
|---|---|---|
| New | Behavior that does not exist | Reuse existing patterns first; no new dependency without asking |
| Enhance | Change existing behavior | Record Current behavior and Preserve before editing |
| Customize | Make existing behavior configurable or extensible | Prefer config or an existing extension point; new switch defaults keep old behavior |
| Fix | Correct a defect | Write the failing check first; change the narrowest layer |

## Loop
1. **Identify.** Use the given brick id, or create the file from `brick-template.md`. New id: search the dashboard for the next free one; never read it whole, never guess. Write the brick file path on one line to `.claude/active-brick.txt` (the approval hook reads it).
2. **Load only** the brick file, its `Read:` list, the one service `SKILL.md`, and the brick's dashboard row (found by search).
3. **Existing code (Enhance, Customize, Fix).** Read only the `Touches:` paths and their direct callers (search). Write `Current behavior` and `Preserve`. Baseline means only the existing critical tests that cover the `Touches:` paths, never the full suite. Run them first and paste the result as `Baseline`. No tests exist? Say so. Never claim behavior is preserved without a check.
4. **Plan.** Three lines in the file: approach, first critical test, out of scope. **Stop.** Wait for the human to write `Approved: <name, date>`. Never write that line yourself.
5. **Build** inside `Touches:`. Surgical: match style, no refactor of neighbours, no speculative code. Add a new test only for a risk rule (money, data corruption, idempotency, sensitive data, or a guardrail); typically one, and say which rule it covers. No tests for getters, plain mapping or wiring. When the code works, run `code-documentation` on the changed files (class, public behavior, conditions, config) before review.
6. **Test.** Run only this brick's critical test(s) and the same baseline tests again. Never run the full suite unless the brick says so. Paste real output. A test that cannot run goes under `Not run:`.
7. **Review.** Run `security-review`. Run `code-review`, or the reviewer subagents if `Mode: multi`. Paste findings; every finding gets fix, accept (reason) or defer.
8. **Record.** Update the brick file. Update that brick's one dashboard row (rules below).
9. **Close.** Fill `Not run:`, `Rollback:` and a handoff of at most 10 lines, record tokens if known, then stop. Do not start another brick in this session.
10. **Human review.** The human checks the diff and evidence, then sets the status to Done. Claude changes it only if the human explicitly asks.

## Dashboard row (`BRICKS-OVERVIEW.md`)
- Format: `| <ID> | [Title](<relative path to brick file>) | <Status> | <date> |`. Match neighbouring rows exactly.
- Status words: Not started, In progress, Done, Deferred, Blocked, then in brackets what was actually run, e.g. `(MockMvc test and live run)`, `(unit test; no live run)`.
- You may set `In progress (built, awaiting review)`. Never write `Done`.
- Edit your row only. Do not edit the Progress headline, per-service counts or build-order text; tell the human those may need updating.

## Existing-code rules
- **Preserve.** Public contracts, status codes, defaults and switch behavior stay unless the brick says otherwise and the human approved it.
- **Compatible by default.** New field optional, new switch off or old-behavior by default, old callers unaffected.
- **Copied DTOs.** If a record is copied across services, say which copies exist and that no contract test covers them.
- **Rollback.** Say how to undo: which files, which switch. The repo may have no git; name the snapshot step.

## Hard stops (stop and ask the human)
A guardrail would break. An open decision is needed. The change needs a file outside `Touches:`. A real secret or real customer data is needed. An existing contract would change. The critical test cannot run.

## Never
Claim done without running the check. Edit guardrails or skills. Put counts or percentages in any file. Commit, push, or publish.
