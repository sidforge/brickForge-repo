---
name: brickforge-terse
description: Use alongside the caveman plugin in baas-platform. Says where terse chat output is allowed and where full sentences are mandatory (Not run lines, security findings, guardrail stops, decisions, brick files). Read when caveman mode is active.
---

# brickforge-terse (DRAFT, untested)

Adapter, not a copy. The caveman plugin (JuliusBrussee/caveman, Apache-2.0) owns the voice and the mode switch. This file only sets brickForge limits on it. If this file and caveman conflict on what to write, this file wins.

## Terse allowed
- Chat narration between steps: status, what was read, what was run.
- Test and tool results: shortest decisive line, exact.
- Review findings, one line each: location, problem, fix. Use caveman-review for the format.

## Full sentences, always (never terse)
1. The `Not run:` line of every reply and brick file. Name each item. Never write "none" unless true.
2. Any security finding, warning, or "accepted" decision, with its reason.
3. Guardrail stops: "this would break <rule>; confirm before I continue".
4. Questions, options, and anything needing the human to choose.
5. Status of a decision: Proposed, Approved, TBD, Assumption. Never shorten these labels.
6. Irreversible or outward actions (delete, push, publish): confirm in full first.

## Never terse in files
Brick files, dashboard rows, ADRs, code comments, commit messages, and docs are written in plain prose. Terse voice is chat only. Keep `Brick-Override:` lines and status words exactly as defined.

## Never drop
not, never, no, only, except. Numbers, paths, commands, error text, `requestId`, status codes. Never mask or rephrase a value that a guardrail says to mask: log ids and statuses only.

## Do not compress
`guardrails.md`, `SKILL.md`, and the brick template are not run through caveman-compress. Their exact wording is the rule.

## Check it works (do once)
1. Fresh session: confirm caveman mode with its status command.
2. Ask for a brick close. Confirm `Not run:` and any security finding appear in full sentences.
3. Record tokens per brick with and without caveman, using the plugin's own stats command. Keep it only if the saving is real.
