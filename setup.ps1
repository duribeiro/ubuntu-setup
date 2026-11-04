#requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param([switch]$DryRun, [string]$ProfilePath = $PROFILE.CurrentUserAllHosts,
      [switch]$ConfigureTerminal, [string]$TerminalSettingsPath)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw 'On Linux/macOS run bash setup.sh.' }
$arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
if ($arch -notin @('x86', 'x64', 'arm64')) { throw "Unsupported architecture: $arch" }
Write-Host "Platform: Windows / $arch"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'Install Microsoft App Installer (winget) first.' }
$packages = [ordered]@{
    git = 'Git.Git'; gh = 'GitHub.cli'; node = 'OpenJS.NodeJS.LTS'
    fzf = 'junegunn.fzf'; zoxide = 'ajeetdsouza.zoxide'; bat = 'sharkdp.bat'
    lsd = 'lsd-rs.lsd'; rg = 'BurntSushi.ripgrep.MSVC'; fd = 'sharkdp.fd'
    fastfetch = 'Fastfetch-cli.Fastfetch'; 'oh-my-posh' = 'JanDeDobbeleer.OhMyPosh'
}
# DryRun and WhatIf return before installs, font operations, backups or profile writes.
if ($DryRun -or $WhatIfPreference) {
    foreach ($name in $packages.Keys) {
        Write-Host "[dry-run] ensure $name ($($packages[$name])) architecture=$arch"
    }
    Write-Host "[dry-run] update managed profile block: $ProfilePath"
    if ($ConfigureTerminal) { Write-Host '[dry-run] install FiraCode Nerd Font and configure Dracula in Windows Terminal' }
    return
}
$failed = @()
foreach ($name in $packages.Keys) {
    if (Get-Command $name -ErrorAction SilentlyContinue) { continue }
    if ($PSCmdlet.ShouldProcess($packages[$name], 'Install package')) {
        & winget install --exact --id $packages[$name] --architecture $arch --silent --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { $failed += $name; Write-Warning "Installation failed: $name (exit $LASTEXITCODE)" }
    }
}
# Include executable paths registered by the installers in this process.
$env:PATH = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
. "$PSScriptRoot/scripts/windows-config.ps1"
if ($PSCmdlet.ShouldProcess($ProfilePath, 'Update managed productivity block with backup')) {
    Update-ProductivityProfile -Path $ProfilePath -Content (Get-Content "$PSScriptRoot/assets/productivity.ps1" -Raw)
}
if ($ConfigureTerminal -and $PSCmdlet.ShouldProcess('Windows Terminal', 'Install font and configure appearance')) {
    if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) { throw 'Oh My Posh is required to install FiraCode Nerd Font.' }
    $fontDirs = @("$env:LOCALAPPDATA/Microsoft/Windows/Fonts", "$env:WINDIR/Fonts")
    $font = $fontDirs | ForEach-Object { Get-ChildItem $_ -Filter 'FiraCodeNerdFont*' -ErrorAction SilentlyContinue }
    if (-not $font) {
        & oh-my-posh font install FiraCode
        if ($LASTEXITCODE -ne 0) { throw 'Nerd Font installation failed; terminal settings were not changed.' }
        $font = $fontDirs | ForEach-Object { Get-ChildItem $_ -Filter 'FiraCodeNerdFont*' -ErrorAction SilentlyContinue }
        if (-not $font) { throw 'Nerd Font not found after installation; terminal settings were not changed.' }
    }
    if (-not $TerminalSettingsPath) {
        $candidates = @(
            "$env:LOCALAPPDATA/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json",
            "$env:LOCALAPPDATA/Microsoft/Windows Terminal/settings.json"
        )
        $TerminalSettingsPath = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    }
    if ($TerminalSettingsPath) { Update-ProductivityTerminal -Path $TerminalSettingsPath }
    else { Write-Warning 'Windows Terminal settings not found; appearance left unchanged.' }
}
if ($failed.Count) { throw "Packages failed: $($failed -join ', '). Reopen PowerShell and retry; successful installs are retained." }
Write-Host 'Setup complete. Open a new PowerShell session.'
