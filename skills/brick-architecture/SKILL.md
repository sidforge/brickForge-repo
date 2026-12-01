---
name: brick-architecture
description: Use when a request is larger than one brick (a new module, a service, or a significant enhancement) or when design choices are needed before building. Breaks the request into at most 5 bricks, finds extension points in the existing code, labels decisions Proposed or TBD, and stops for human approval. Writes no code.
---

# brick-architecture (DRAFT, untested)

Design stage of brickForge. It proposes. The human decides. Inherits the guardrails files. If the request fits one brick, use `brick` instead.

## Reference example (read only when unsure of the format)
Closest existing plan: `docs/open-account-v02-tracks.md` (human: confirm; it is a plan, not a breakdown in this template). Read it once to see how work was split into bricks; copy the shape, not the content. Do not load it every session.

## Steps
1. **Restate** the request in 2 lines and name the readings if it has more than one.
2. **Scan existing code** (new or changed areas only). Use search. Find: similar code to reuse, extension points, config switches, contracts and copied DTOs touched, the owning service, and the guardrails involved. Report what you found with paths. Do not read the whole repo or the whole dashboard.
3. **List decisions.** Label each: Defined, Proposed, TBD, Assumption or Approved. Open decisions in `CLAUDE.md` ("Open decisions") stay TBD. Never fill one in.
4. **For each significant TBD,** give at most two options with benefit, trade-off and a recommendation marked PROPOSED.
5. **Break down** into at most 5 bricks using `breakdown-template.md`. Each brick: change type, one behavior, one service, Done when, critical test, Touches, Depends on, risks.
6. **Extensibility is a brick, not a promise.** If the request says extensible, name the extension point and its test (for example: versioned payload with one mapper per version; unknown fields tolerated; behavior chosen by config). If you cannot name one, say the request is under-specified and ask.
7. **Write** `docs/designs/<name>-breakdown.md`. No code, no brick files yet.
8. **Stop.** Ask the human to approve, edit or reject. The human writes `Approved: <name, date>` in the file. Only then create the brick files with Status Not started.

## Output rules
Short. A table of bricks, a table of decisions, a list of questions. Questions that change the design are asked, not guessed. State what you could not check.

## Never
Write code. Approve your own breakdown. Add a technology the stack docs do not list without marking it Proposed. Redesign what the request does not touch. Put counts in any file.
