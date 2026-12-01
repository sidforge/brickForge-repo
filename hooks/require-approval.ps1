# Copyright (c) 2026 Siddharth Bhattacharya <sidneomatrix@gmail.com>. All rights reserved.
# v2, covered by tests/test-hooks.ps1. PreToolUse hook for Edit/Write/MultiEdit.
# 1) Claude must never write a filled Approved line: hard deny (guardrail, no Allow button).
# 2) Code edits without an active approved brick, or outside Touches: in-chat ask instead of exit 2.
# Always exits 0. Parse or file problems fall through to exit 0 so the hook cannot hang or dead-end a session.
$raw = [Console]::In.ReadToEnd()
try { $j = $raw | ConvertFrom-Json } catch { exit 0 }
function Out($d, $m) {
  @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = $d; permissionDecisionReason = $m } } | ConvertTo-Json -Compress -Depth 4
  exit 0
}
$p = $j.tool_input.file_path
if (-not $p) { exit 0 }
$n = ($p.Replace([char]92, '/'))

# Only brick files (not docs, templates or skills that merely explain the line) get the hard deny.
$text = ''
foreach ($k in 'new_string', 'content') { if ($j.tool_input.$k) { $text += [string]$j.tool_input.$k } }
$isBrickFile = $n -match '/docs/bricks/[^/]+\.md$'
if ($isBrickFile -and $text -match '\*\*Approved:\*\*[ \t]*[^<\s]') { Out 'deny' 'Only the human writes the Approved line. Ask the human to approve in chat.' }

$codePath = ($n -match '/(services|mocks|platform-libs)/') -and ($n -notmatch '/docs/')
if (-not $codePath) { exit 0 }

$root = $j.cwd; if (-not $root) { $root = (Get-Location).Path }
$rootN = ($root.Replace([char]92, '/')).TrimEnd('/')
$ptr = Join-Path $root '.claude/active-brick.txt'
if (-not (Test-Path $ptr)) { Out 'ask' 'No active brick. Allow this code edit anyway?' }
$brick = ([string](Get-Content $ptr -TotalCount 1 -ErrorAction SilentlyContinue)).Trim()
if (-not $brick) { Out 'ask' 'active-brick.txt is empty. Allow this code edit anyway?' }
if (-not (Test-Path $brick)) { $brick = Join-Path $root $brick }
if (-not (Test-Path $brick)) { Out 'ask' "Active brick file not found: $brick. Allow this code edit anyway?" }
$b = Get-Content $brick -Raw

# First value char must be neither '<' (placeholder) nor whitespace; [^<\r\n] alone matched the space after the colon.
if ($b -notmatch '\*\*Approved:\*\*[ \t]*([^<\s][^\r\n]*)') { Out 'ask' 'Active brick has no human Approved line yet. Allow this code edit anyway?' }
if ($b -notmatch '\*\*Touches:\*\*[ \t]*([^<\s][^\r\n]*)') { Out 'ask' 'Active brick has no Touches paths. Allow this code edit anyway?' }
$touches = $Matches[1] -split '[,;]' | ForEach-Object { ($_.Trim().Replace([char]92, '/')) -replace '^\./', '' } | ForEach-Object { $_.ToLower() } | Where-Object { $_ }

$rel = $n
if ($n.ToLower().StartsWith($rootN.ToLower() + '/')) { $rel = $n.Substring($rootN.Length + 1) }
$rel = $rel.ToLower()
foreach ($t in $touches) { if ($rel.StartsWith($t)) { exit 0 } }
Out 'ask' "Edit outside the brick's Touches paths: $rel. Allow, and add the path to Touches later?"
