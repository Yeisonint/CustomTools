# install.ps1 - Windows wrapper: runs scripts/install.sh (or install-deps.sh) with Git Bash.
# Usage:  .\scripts\install.ps1 --project C:\path\to\repo --providers claude,gemini --coder gemini --chat-lang Spanish
#         .\scripts\install.ps1 -Deps --recommended
param([switch]$Deps, [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest)
$ErrorActionPreference = 'Stop'
$bash = @(
  "$env:ProgramFiles\Git\bin\bash.exe",
  "${env:ProgramFiles(x86)}\Git\bin\bash.exe",
  "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $bash) { throw 'Git Bash not found: install Git for Windows (winget install Git.Git).' }
$script = if ($Deps) { 'install-deps.sh' } else { 'install.sh' }
$path = (Join-Path $PSScriptRoot $script) -replace '\\', '/'
# convert Windows paths in arguments (C:\x -> /c/x) for bash
$conv = $Rest | ForEach-Object { if ($_ -match '^[A-Za-z]:\\') { '/' + $_.Substring(0,1).ToLower() + ($_.Substring(2) -replace '\\','/') } else { $_ } }
& $bash $path @conv
exit $LASTEXITCODE
