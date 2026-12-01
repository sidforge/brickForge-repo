# Copyright (c) 2026 Siddharth Bhattacharya <sidneomatrix@gmail.com>. All rights reserved.
# v2, covered by tests/test-hooks.ps1. InstructionsLoaded hook: appends what loaded to .claude/loaded.log so you can prove the imports and rules load.
# Never blocks and never prints errors: a missing .claude folder or a locked file is ignored.
$raw = [Console]::In.ReadToEnd()
try {
  $dir = Join-Path (Get-Location).Path '.claude'
  if (Test-Path $dir) {
    $line = (Get-Date -Format 's') + ' ' + ($raw -replace '\s+', ' ')
    Add-Content -Path (Join-Path $dir 'loaded.log') -Value $line -ErrorAction Stop
  }
} catch { }
exit 0
