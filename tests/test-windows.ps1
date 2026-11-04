#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$root/scripts/windows-config.ps1"
function Assert($Condition, $Message) { if (-not $Condition) { throw $Message } }
$temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    $profileFile = Join-Path $temp 'profile.ps1'
    [IO.File]::WriteAllText($profileFile, "# personal`nfunction oracle { ssh oracle }`n")
    $body = Get-Content "$root/assets/productivity.ps1" -Raw
    Update-ProductivityProfile $profileFile $body
    $first = [IO.File]::ReadAllText($profileFile)
    Assert ($first.Contains('function oracle')) 'Personal function lost'
    Update-ProductivityProfile $profileFile $body
    Assert ($first -ceq [IO.File]::ReadAllText($profileFile)) 'Profile not idempotent'
    Assert (@(Get-ChildItem $temp -Filter '*.backup-*').Count -eq 1) 'Unexpected backup count'
    Update-ProductivityProfile $profileFile ($body + "`n# updated")
    Assert ((Get-Content $profileFile -Raw).Contains('# updated')) 'Managed block did not update'
    $badFile = Join-Path $temp 'broken.ps1'
    Set-Content $badFile '# >>> ubuntu-setup productivity >>>'
    $refused = $false
    try { Update-ProductivityProfile $badFile 'new' } catch { $refused = $true }
    Assert $refused 'Malformed block accepted'
    $settingsFile = Join-Path $temp 'settings.json'
    Set-Content $settingsFile '{ /* user comment */ "custom": 42, "profiles": { "list": [{ "name": "personal" }] } }'
    Update-ProductivityTerminal $settingsFile
    $settings = Get-Content $settingsFile -Raw | ConvertFrom-Json -AsHashtable
    Assert ($settings.custom -eq 42) 'Personal settings lost'
    Assert ($settings.profiles.list[0].name -eq 'personal') 'Terminal profiles lost'
    Assert ($settings.profiles.defaults.font.face -eq 'FiraCode Nerd Font') 'Font missing'
    Assert (@($settings.schemes).Count -eq 1) 'Dracula scheme missing'
    $before = [IO.File]::ReadAllText($settingsFile)
    Update-ProductivityTerminal $settingsFile
    Assert ($before -ceq [IO.File]::ReadAllText($settingsFile)) 'Terminal not idempotent'
    Get-ChildItem $root -Recurse -Filter '*.ps1' | ForEach-Object {
        $parseErrors = $null
        [void][Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$parseErrors)
        Assert (-not $parseErrors) "Syntax error: $($_.FullName): $parseErrors"
    }
    Write-Host 'PASS: profile preservation, updates, backups, idempotency, malformed blocks, Terminal JSONC, PowerShell syntax'
} finally {
    $resolvedTemp = [IO.Path]::GetFullPath($temp)
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    if (-not $resolvedTemp.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase)) { throw 'Refusing cleanup outside temporary directory' }
    Remove-Item -LiteralPath $temp -Recurse -Force
}
