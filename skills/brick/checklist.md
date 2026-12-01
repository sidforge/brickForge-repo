# Done checklist (DRAFT). The human ticks it at review.

From the dashboard:
- [ ] "Done when" met
- [ ] Critical tests only, run for this brick
- [ ] No PII in logs or errors; no secrets
- [ ] Sample JSON and schema still match the records
- [ ] Shortcuts commented; known limits in the brick file
- [ ] Brick file and its dashboard row updated together
- [ ] Reply states what was not run

For changes to existing code:
- [ ] Baseline (critical tests covering Touches only) run before and after, results pasted (or "no tests exist" stated)
- [ ] Any new test covers a named risk rule; no test for getters, mapping or wiring; full suite not run
- [ ] Preserved behavior unchanged; new switches default to old behavior
- [ ] Change stayed inside Touches
- [ ] Security check run, each finding has a decision
- [ ] Rollback written
- [ ] Human approval of the plan is on file
