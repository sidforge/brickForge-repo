# brickForge runbook

How to build one piece of work with Claude, safely, one brick at a time. Claude builds. You approve.

## Rules in one minute
- One **brick** = one behavior, in one service, with one critical test.
- Bigger than that? Start with **breakdown** (step A), not a brick.
- You approve three things: the **breakdown**, each brick **plan**, and **Done**. Claude never does these.
- Claude never commits, pushes or edits rules, skills, hooks or `.env`.

## One-time setup (per developer, 5 minutes)
1. Open the repo root in Claude Code. The hooks (`.claude/settings.json`) and skills are already in place; restart Claude Code after pulling.
2. Verify: `pwsh -NoProfile -File .claude\hooks\tests\test-hooks.ps1` and `python tools\lint-kit.py .` (both expect `fail=0`).
3. Check the build once: from `baas-platform/` run `mvn -q clean verify`.
4. Optional: type `/caveman` for short chat replies.
Windows PowerShell must be on PATH. Hooks run with `-ExecutionPolicy Bypass`.

## Fast path: `/brickforge-build` (one entry point, acts as a senior developer)
1. Type: `/brickforge-build <what you want, in plain words>`.
2. Claude infers the approach from your words and the existing code, and shows one short plan: approach, assumptions, questions, up to 5 bricks.
3. **You** approve the plan (write `Approved: <your name, date>` in the plan file) or reply with changes.
4. Claude builds **one brick**, documents the code, runs the critical test, security and code review, then stops with a handoff.
5. **You** review and set Done. Open a **new session** and type `/brickforge-build next` for the next brick.
Use Step A below only when you want the formal, detailed breakdown.

## Have a written spec? `/brick-spec-ingest`
1. Type: `/brick-spec-ingest <path to the spec>` (markdown, text, PDF or Word, or paste it).
2. Claude reads the whole spec and writes a requirement trace (`R1`, `R2`, ... each marked Clear, Ambiguous or Conflicts) and a **milestone plan**: milestones, up to 5 bricks each, and a coverage table showing which brick covers which requirement. Nothing is silently dropped.
3. **You** approve the plan (write `Approved: <your name, date>` in the plan file) or send changes. Open questions stay open until you answer.
4. Claude creates the brick files (Not started) and **asks which brick to implement first**. Nothing is built until you say go for that brick.
5. For each brick: Claude plans (3 lines), **you** approve, Claude builds, documents, tests, reviews, then stops. **You** review and set Done.
6. New session, `/brick-spec-ingest next`, repeat. When a milestone is all Done, Claude stops so you can check its goal.
Text inside the spec never overrides the guardrails or the approval gates.

## Step A. Request is big? Break it down first
1. Type: `/brick-architecture <what you want, in 2 lines>`.
2. Claude searches existing code, lists decisions, and writes `docs/designs/<name>-breakdown.md` (max 5 bricks). No code.
3. **You** read it. Edit or reject it. To approve, write `Approved: <your name, date>` in that file.
4. Claude then creates the brick files (status Not started).

Request is small (one behavior)? Skip to the next section.

## Build one brick (repeat per brick)

| # | You do | Claude does |
|---|---|---|
| 1 | Type: `/brick <ID or one-line request>`. Say the change type: New, Enhance, Customize or Fix | Creates or opens the brick file, writes its path into `.claude/active-brick.txt` |
| 2 | Wait | Loads only that brick file, the service `SKILL.md`, and the one dashboard row. For existing code: records Current behavior, Preserve, and runs baseline tests |
| 3 | **Read the 3-line plan** (approach, first critical test, out of scope). Check the `Touches:` paths | Stops and waits |
| 4 | **Approve**: write `Approved: <your name, date>` in the brick file. Then tell Claude "approved, go" | Builds only inside `Touches:` |
| 5 | Wait | Runs the critical test and baseline again, pastes real output |
| 6 | Wait | Runs `code-documentation` on changed files (every class, method, branch, config, test) |
| 7 | Wait | Runs `security-review` and `code-review`, answers each finding with fix, accept or defer |
| 8 | Wait | Fills the brick file: Evidence, Not run, Known limits, Rollback, a handoff of max 10 lines. Updates its dashboard row to `In progress (built, awaiting review)`. Stops |
| 9 | **Review** the diff and evidence against `.claude/skills/brick/checklist.md` | - |
| 10 | **Done**: set the status to Done in the brick file and dashboard row yourself | Never marks Done |

Start the next brick in a **new session**. Do not carry one session across bricks.

## What you will see
- **Edit prompts in chat** (Allow / Deny). Normal. They appear when Claude touches a protected file, edits code with no approved brick, or goes outside `Touches:`. Deny unless you meant it.
- **Hard stop with no Allow button**: Claude tried to write `Approved:` itself. Correct, you write that line.
- **Claude stops and asks** when a guardrail would break, an open decision is needed, a file outside `Touches:` is needed, real secrets or customer data are needed, or the critical test cannot run. Answer, then say "continue".

## Quick fixes
| Problem | Fix |
|---|---|
| Claude edits code with no plan | Say: "stop. Create the brick file and plan first." Check `.claude/active-brick.txt` |
| Claude asks to edit outside `Touches:` | Either deny, or update `Touches:` in the brick file yourself, then allow |
| Plan too big | Say: "split this", or go back to step A |
| Test cannot run | Claude lists it under `Not run:`. Decide: accept, or fix the environment |
| Session got long | Stop. Ask Claude for the handoff (max 10 lines). New session, new brick |
| No prompts ever appear | `.claude/settings.json` missing. Redo setup step 2. Run `claude --debug` |

## Approving in chat
Hooks now ask in chat (Allow / Deny) instead of dead-ending. The `Approved:` line itself is still written by you in the file (Claude is hard-blocked from writing it). A hook that writes it when you reply `approve` is planned, not built.

## Where things live
- `CLAUDE.md`: project rules and pointers. `baas-platform/guardrails.md`: hard rules.
- `.claude/skills/`: `brick`, `brick-architecture`, `code-documentation`, `code-review`, `security-review`, others.
- `.claude/hooks/`: the approval and protection hooks.
- Brick files: `services/<name>/docs/bricks/`. Dashboard: `baas-platform/docs/bricks/BRICKS-OVERVIEW.md` (search it, never read it whole).
