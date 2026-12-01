# Copyright (c) 2026 Siddharth Bhattacharya <sidneomatrix@gmail.com>. All rights reserved.
# Test harness for protect-rules and require-approval hooks.
# Usage: pwsh -NoProfile -File test-hooks.ps1 [-HookDir <dir holding protect-rules.ps1 and require-approval.ps1>]
param([string]$HookDir = (Join-Path $PSScriptRoot ".."))
$ErrorActionPreference = 'Stop'
$HookDir = (Resolve-Path $HookDir).Path   # child shells start in a temp dir, so the path must be absolute

# Fixture repo
$root = Join-Path ([IO.Path]::GetTempPath()) ("hooktest-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$null = New-Item -ItemType Directory -Force "$root/.claude", "$root/baas-platform/services/account-service/docs/bricks", "$root/baas-platform/services/account-service/src"
$brickOk = "$root/baas-platform/services/account-service/docs/bricks/A1.md"
$brickNoAppr = "$root/baas-platform/services/account-service/docs/bricks/A2.md"
$brickNoTouch = "$root/baas-platform/services/account-service/docs/bricks/A3.md"
Set-Content $brickOk "**Touches:** baas-platform/services/account-service/src, ./baas-platform/platform-libs/`n**Approved:** Sid, 2026-12-01`n"
Set-Content $brickNoAppr "**Touches:** baas-platform/services/account-service/src`n**Approved:** <written by the human only>`n"
Set-Content $brickNoTouch "**Touches:** <paths>`n**Approved:** Sid, 2026-12-01`n"
$ptr = "$root/.claude/active-brick.txt"

function Find-Hook($name) {
  $p = Join-Path $HookDir "$name.ps1"; if (Test-Path $p) { return $p }
  throw "hook not found: $name in $HookDir"
}
$hooks = @{ protect = Find-Hook 'protect-rules'; approval = Find-Hook 'require-approval' }
$shells = @()
foreach ($s in 'powershell', 'pwsh') { if (Get-Command $s -ErrorAction SilentlyContinue) { $shells += $s } }

$script:pass = 0; $script:fail = 0
function Run($shell, $hook, $obj) {
  $json = $obj | ConvertTo-Json -Compress -Depth 6
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = $shell
  $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$hook`""
  $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.UseShellExecute = $false; $psi.WorkingDirectory = $root
  $p = [Diagnostics.Process]::Start($psi)
  $p.StandardInput.Write($json); $p.StandardInput.Close()
  if (-not $p.WaitForExit(15000)) { $p.Kill(); return @{ code = 'TIMEOUT'; decision = ''; err = '' } }
  $out = $p.StandardOutput.ReadToEnd().Trim(); $err = $p.StandardError.ReadToEnd().Trim()
  $d = ''
  if ($out) { try { $d = ($out | ConvertFrom-Json).hookSpecificOutput.permissionDecision } catch { $d = "BADJSON:$out" } }
  return @{ code = $p.ExitCode; decision = $d; err = $err }
}
function T($label, $hookKey, $inp, $expect, $ptrContent = $null) {
  if ($null -eq $ptrContent) { Remove-Item $ptr -ErrorAction SilentlyContinue } else { Set-Content $ptr $ptrContent }
  foreach ($sh in $shells) {
    $r = Run $sh $hooks[$hookKey] $inp
    $ok = ($r.code -eq 0) -and ($r.decision -eq $expect) -and (-not $r.err)
    if ($ok) { $script:pass++ } else { $script:fail++ }
    '{0,-4} [{1,-10}] {2}  (exit={3} decision="{4}" want="{5}" stderr="{6}")' -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $sh, $label, $r.code, $r.decision, $expect, $r.err
  }
}
function E($path, $new = $null, $cwd = $root) {
  $ti = @{ file_path = $path }; if ($null -ne $new) { $ti.new_string = $new }
  @{ cwd = $cwd; tool_name = 'Edit'; tool_input = $ti }
}
$svc = "$root/baas-platform/services/account-service"
$bs = { param($s) $s.Replace('/', '\') }   # backslash variant of a path

'--- protect-rules ---'
T 'plain code file passes'            protect (E "$svc/src/Foo.java") ''
T 'SKILL.md asks'                     protect (E "$root/.claude/skills/x/SKILL.md") 'ask'
T 'SKILL.md backslash path asks'      protect (E (& $bs "$root/.claude/skills/x/SKILL.md")) 'ask'
T 'hooks dir asks'                    protect (E "$root/.claude/hooks/a.ps1") 'ask'
T 'rules dir asks'                    protect (E "$root/.claude/rules/token-optimizer.md") 'ask'
T 'agents dir asks'                   protect (E "$root/.claude/agents/code-reviewer.md") 'ask'
T 'settings.json asks'                protect (E "$root/.claude/settings.json") 'ask'
T 'settings.local.json asks'          protect (E "$root/.claude/settings.local.json") 'ask'
T 'CLAUDE.md asks'                    protect (E "$root/CLAUDE.md") 'ask'
T 'claude.md lowercase asks'          protect (E "$root/baas-platform/claude.md") 'ask'
T 'guardrails.md asks'                protect (E "$root/baas-platform/guardrails.md") 'ask'
T 'guardrails-core.md asks'           protect (E "$root/baas-platform/guardrails-core.md") 'ask'
T '.env asks'                         protect (E "$root/baas-platform/.env") 'ask'
T '.env.local asks'                   protect (E "$root/baas-platform/.env.local") 'ask'
T '.env.example passes'               protect (E "$root/baas-platform/.env.example") ''
T '.env.sample passes'                protect (E "$root/baas-platform/.env.sample") ''
T 'environment.md passes'             protect (E "$root/docs/environment.md") ''
T 'docs plan passes'                  protect (E "$root/docs/some-plan.md") ''
T 'path with spaces + SKILL asks'     protect (E "$root/my dir/.claude/skills/x/SKILL.md") 'ask'
T 'no file_path passes'               protect @{ cwd = $root; tool_input = @{ command = 'ls' } } ''
T 'empty object passes'               protect @{} ''
T 'MultiEdit shape asks'              protect @{ cwd = $root; tool_name = 'MultiEdit'; tool_input = @{ file_path = "$root/CLAUDE.md"; edits = @(@{ old_string = 'a'; new_string = 'b' }) } } 'ask'

'--- require-approval ---'
$java = "$svc/src/Foo.java"
T 'non-code file passes'              approval (E "$root/docs/readme.md") ''
T 'code, no active brick asks'        approval (E $java) 'ask'
T 'code, pointer to missing brick asks' approval (E $java) 'ask' "$root/nope.md"
T 'code, brick has no Approved asks'  approval (E $java) 'ask' $brickNoAppr
T 'code, brick has no Touches asks'   approval (E $java) 'ask' $brickNoTouch
T 'code inside Touches passes'        approval (E $java) '' $brickOk
T 'code inside Touches backslash'     approval (E (& $bs $java) $null (& $bs $root)) '' $brickOk
T 'code inside ./Touches (platform-libs) passes' approval (E "$root/baas-platform/platform-libs/baas-common/X.java") '' $brickOk
T 'code outside Touches asks'         approval (E "$root/baas-platform/services/kyc-service/src/K.java") 'ask' $brickOk
T 'relative pointer path works'       approval (E $java) '' "baas-platform/services/account-service/docs/bricks/A1.md"
T 'code with no cwd field, runs in repo' approval @{ tool_input = @{ file_path = $java } } '' $brickOk
T 'Approved line in brick file denies' approval (E $brickNoAppr '**Approved:** Claude, 2026') 'deny' $brickOk
T 'Approved line via Write content denies' approval @{ cwd = $root; tool_input = @{ file_path = $brickNoAppr; content = "x`n**Approved:** Bob" } } 'deny' $brickOk
T 'Approved placeholder in brick file passes' approval (E $brickNoAppr '**Approved:** <written by the human only>') '' $brickOk
T 'Approved text in template passes'  approval (E "$root/.claude/skills/brick/brick-template.md" '**Approved:** Bob') '' $brickOk
T 'Approved text in plan doc passes'  approval (E "$root/docs/plan.md" '**Approved:** Bob') '' $brickOk
T 'docs under services passes'        approval (E "$svc/docs/how-to-test.md") '' $brickOk
T 'no file_path passes'               approval @{ cwd = $root; tool_input = @{ command = 'ls' } } ''
T 'empty object passes'               approval @{} ''

'--- robustness (raw stdin) ---'
foreach ($k in 'protect', 'approval') {
  foreach ($sh in $shells) {
    foreach ($case in @(@('garbage', 'not json'), @('empty', ''), @('truncated', '{"tool_input":{"file_pa'))) {
      $psi = New-Object Diagnostics.ProcessStartInfo; $psi.FileName = $sh
      $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($hooks[$k])`""
      $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.UseShellExecute = $false
      $p = [Diagnostics.Process]::Start($psi); $p.StandardInput.Write($case[1]); $p.StandardInput.Close()
      $done = $p.WaitForExit(15000); $o = $p.StandardOutput.ReadToEnd().Trim(); $e = $p.StandardError.ReadToEnd().Trim()
      $ok = $done -and $p.ExitCode -eq 0 -and -not $o -and -not $e
      if ($ok) { $script:pass++ } else { $script:fail++ }
      '{0,-4} [{1,-10}] {2}: {3} fails open (exit={4})' -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $sh, $k, $case[0], $(if ($done) { $p.ExitCode } else { 'TIMEOUT' })
    }
  }
}

Remove-Item $root -Recurse -Force -ErrorAction SilentlyContinue
"`nshells tested: $($shells -join ', ')   pass=$script:pass fail=$script:fail"
if ($script:fail) { exit 1 }
