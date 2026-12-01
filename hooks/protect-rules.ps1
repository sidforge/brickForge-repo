# Copyright (c) 2026 Siddharth Bhattacharya <sidneomatrix@gmail.com>. All rights reserved.
# v2, covered by tests/test-hooks.ps1. PreToolUse hook for Edit/Write/MultiEdit.
# Non-blocking: protected files trigger an in-chat Allow/Deny prompt (permissionDecision "ask") instead of exit 2.
# Always exits 0. Any parse problem falls through to exit 0 (no prompt, no block), so the hook can never hang a session.
$raw = [Console]::In.ReadToEnd()
try { $j = $raw | ConvertFrom-Json } catch { exit 0 }
$p = $j.tool_input.file_path
if (-not $p) { exit 0 }
$n = ($p.Replace([char]92, '/')).ToLower()
# .env.example and similar templates are not secrets, so only exact .env and .env.<name> other than example/sample/template ask.
$protected = @('/guardrails.md', '/guardrails-core.md', '/claude.md', '/skill.md',
               '/.claude/settings', '/.claude/hooks/', '/.claude/skills/', '/.claude/rules/', '/.claude/agents/')
$hit = $false
foreach ($x in $protected) { if ($n.Contains($x)) { $hit = $true; break } }
if (-not $hit -and $n -match '/\.env(\.(?!example|sample|template)[^/]+)?$') { $hit = $true }
if ($hit) {
  $o = @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = 'ask';
          permissionDecisionReason = "Rule, skill, hook or secret file: $p. Humans own these. Allow this one edit?" } }
  $o | ConvertTo-Json -Compress -Depth 4
}
exit 0
