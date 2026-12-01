---
name: karpathy-principles
description: Use when planning or changing any code in baas-platform. Four working principles: think before coding, simplicity first, surgical changes, goal-driven execution.
---

# karpathy-principles (DRAFT)

Source: parent `SKILL.md` section 1. If this copy and the parent differ, the parent wins.

1. **Think before coding.** State assumptions. If the request has more than one reading, name them and ask, or pick the simplest and say so. Do not hide confusion. Push back when a simpler path exists.
2. **Simplicity first.** Minimum code that solves the stated problem. No speculative features, abstractions, config knobs or "for later" code. If 200 lines could be 50, rewrite.
3. **Surgical changes.** Touch only what the task needs. Match existing style, even if you would do it differently. Do not refactor or reformat adjacent code. Remove only the dead code your own change created; mention unrelated dead code instead of deleting it.
4. **Goal-driven execution.** Turn the task into a verifiable goal ("endpoint returns 409 on duplicate key", not "add validation"). For multi-step work, write a short plan with a check per step, then loop until each check passes.
