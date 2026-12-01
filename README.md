# brickforge (Claude Code plugin)

Build code one approved brick at a time. Humans approve the plan and Done; Claude never does.

## What you get
| Skill (slash command) | Use |
|---|---|
| `/brickforge:brickforge-build` | plain request in, loose architecture, one approved brick at a time (senior-dev role) |
| `/brickforge:brick-spec-ingest` | written spec in, milestone plan of bricks, approval, then build brick by brick |
| `/brickforge:brick` | the one-brick loop: plan gate, build, test, review, record |
| `/brickforge:brick-architecture` | formal breakdown for work larger than one brick |
| `/brickforge:code-documentation` | thorough code-level docs: every class, method, branch, async/failure path, config, test |
| `/brickforge:code-review`, `/brickforge:security-review` | review a finished brick (agents `code-reviewer`, `security-reviewer` for multi mode) |
| `/brickforge:karpathy-principles`, `/brickforge:token-optimizer`, `/brickforge:brickforge-terse` | working principles, token discipline, terse output rules |

Hooks (on by default with the plugin, non-blocking: they ask in chat with Allow/Deny):
- protected files (rules, skills, hooks, `.env`): ask
- code edit with no approved brick, or outside the brick's `Touches:`: ask
- Claude writing a filled `Approved:` line in a brick file: hard deny

## Install in a project (for example finwell)
1. Add the marketplace and install (pick one):
   - from GitHub: `/plugin marketplace add <your-github-user>/brickforge-plugin` then `/plugin install brickforge@brickforge-marketplace`
   - from a local folder: `/plugin marketplace add D:\path\to\brickforge-plugin` then `/plugin install brickforge@brickforge-marketplace`
   - or load for one session: `claude --plugin-dir D:\path\to\brickforge-plugin`
2. One-time project files (a plugin cannot ship these): copy from `project-template/` into the project root, then review and edit:
   - `CLAUDE.md`, `guardrails-core.md`, `guardrails.md`, `context-brief.md`
   - `.claude/rules/token-optimizer.md`
   - append `.gitignore.brickforge` to the project `.gitignore`
   `guardrails.md`, `CLAUDE.md` and `context-brief.md` are written for the baas-platform project: edit them to your project before relying on them.
3. Restart Claude Code. Check `/skills` and `/hooks`.
4. Follow `RUNBOOK.md`.

Notes:
- Skills are namespaced by the plugin name: type `/brickforge:brick`, not `/brick`. In the skill text, names such as `brick` or `code-review` mean the skills of this plugin.
- Windows PowerShell must be on PATH; hooks run with `-ExecutionPolicy Bypass`.
- Per-developer files `.claude/active-brick.txt` and `.claude/loaded.log` are created in the project, not in the plugin.

## Tests
`pwsh -NoProfile -File hooks/tests/test-hooks.ps1` (expect `fail=0`), `python tools/validate-plugin.py .` (expect `fail=0`).
