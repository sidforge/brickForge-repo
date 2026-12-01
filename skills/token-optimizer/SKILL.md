---
name: token-optimizer
description: Use when closing a brick, when a session feels long, or when asked about token cost. Records tokens per brick and checks that the always-loaded files and session have stayed small. The short always-on rules live in .claude/rules/token-optimizer.md.
---

# token-optimizer (DRAFT)

The always-on rules are in `.claude/rules/token-optimizer.md`. This skill only measures.

## At brick close
1. Read tokens from the session usage view (VERIFY where your version shows it; the caveman plugin has a stats command, VERIFY).
2. Write one line in the brick file `Record`: `Tokens: <number> (source: <view>)`. If unavailable write `Tokens: not measured`. Never estimate.
3. Note anything that cost a lot: a file read in full, a long test output, a repeated search.

## When the session is long
Stop after the current brick. Write the handoff. Suggest a fresh session.

## Check size (when asked)
List the always-loaded files with word counts. Compare to the last recorded counts. Report growth. Do not edit them.
