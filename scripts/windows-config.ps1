# Functions are separate to allow verification with temporary files.
function Update-ProductivityProfile {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$Content)
    $start = '# >>> ubuntu-setup productivity >>>'
    $end = '# <<< ubuntu-setup productivity <<<'
    $old = if (Test-Path -LiteralPath $Path) { [IO.File]::ReadAllText($Path) } else { '' }
    $block = $start + "`n" + $Content.TrimEnd() + "`n" + $end
    if ($old.Contains($start) -or $old.Contains($end)) {
        if ([regex]::Matches($old, [regex]::Escape($start)).Count -ne 1 -or
            [regex]::Matches($old, [regex]::Escape($end)).Count -ne 1 -or $old.IndexOf($end) -lt $old.IndexOf($start)) {
            throw 'Malformed managed profile block; no changes made.'
        }
        $new = $old.Substring(0, $old.IndexOf($start)) + $block + $old.Substring($old.IndexOf($end) + $end.Length)
    } else {
        $separator = if ($old -and -not $old.EndsWith("`n")) { "`n" } else { '' }
        $new = $old + $separator + $block + "`n"
    }
    if ($new -ceq $old) { return }
    $parent = Split-Path -Parent $Path
    if ($parent) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    if (Test-Path -LiteralPath $Path) { Copy-Item -LiteralPath $Path -Destination "$Path.backup-setup-$(Get-Date -Format yyyyMMdd-HHmmss-fffffff)" }
    [IO.File]::WriteAllText($Path, $new)
}
function Update-ProductivityTerminal {
    param([Parameter(Mandatory)][string]$Path)
    $old = [IO.File]::ReadAllText($Path)
    # PowerShell 7 accepts JSONC comments. Serialization normalizes formatting.
    $settings = ConvertFrom-Json -InputObject $old -AsHashtable
    if (-not $settings.profiles) { $settings.profiles = @{} }
    if (-not $settings.profiles.defaults) { $settings.profiles.defaults = @{} }
    if (-not $settings.profiles.defaults.font) { $settings.profiles.defaults.font = @{} }
    $settings.profiles.defaults.font.face = 'FiraCode Nerd Font'
    $settings.profiles.defaults.colorScheme = 'Dracula'
    if (-not (@($settings.schemes) | Where-Object { $_.name -eq 'Dracula' })) {
        $dracula = @{
            name='Dracula'; background='#282A36'; foreground='#F8F8F2'; cursorColor='#F8F8F2'; selectionBackground='#44475A'
            black='#21222C'; red='#FF5555'; green='#50FA7B'; yellow='#F1FA8C'; blue='#BD93F9'; purple='#FF79C6'; cyan='#8BE9FD'; white='#F8F8F2'
            brightBlack='#6272A4'; brightRed='#FF6E6E'; brightGreen='#69FF94'; brightYellow='#FFFFA5'; brightBlue='#D6ACFF'; brightPurple='#FF92DF'; brightCyan='#A4FFFF'; brightWhite='#FFFFFF'
        }
        $settings.schemes = @($settings.schemes | Where-Object { $null -ne $_ }) + @($dracula)
    }
    $new = ConvertTo-Json -InputObject $settings -Depth 100
    # Compare normalized JSON to avoid repeated writes and backups.
    if ($new -ceq (ConvertTo-Json -InputObject (ConvertFrom-Json -InputObject $old -AsHashtable) -Depth 100)) { return }
    Copy-Item -LiteralPath $Path -Destination "$Path.backup-setup-$(Get-Date -Format yyyyMMdd-HHmmss-fffffff)"
    [IO.File]::WriteAllText($Path, $new)
}
