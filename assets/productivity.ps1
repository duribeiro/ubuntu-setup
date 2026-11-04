if (Get-Module -ListAvailable posh-git) { Import-Module posh-git }
if (Get-Module -ListAvailable Terminal-Icons) { Import-Module Terminal-Icons }
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $theme = if ($env:POSH_THEMES_PATH) { Join-Path $env:POSH_THEMES_PATH 'json.omp.json' } else { $null }
    if ($theme -and (Test-Path -LiteralPath $theme)) { oh-my-posh init pwsh --config $theme | Invoke-Expression }
    else { oh-my-posh init pwsh | Invoke-Expression }
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) { Invoke-Expression (& zoxide init powershell | Out-String) }
if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine
    try {
        Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView
        Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
        if (Get-Command fzf -ErrorAction SilentlyContinue) {
            Set-PSReadLineKeyHandler -Chord Ctrl+r -ScriptBlock {
                $choice = Get-Content (Get-PSReadLineOption).HistorySavePath -ErrorAction SilentlyContinue | fzf --tac --no-sort
                if ($choice) { [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine(); [Microsoft.PowerShell.PSConsoleReadLine]::Insert([string]$choice) }
            }
        }
    } catch { Write-Verbose $_ }
}
if (Get-Command lsd -ErrorAction SilentlyContinue) {
    Set-Alias -Name ls -Value lsd -Scope Global -Option AllScope -Force
    function global:ll { lsd -l @args }
    function global:la { lsd -a @args }
    function global:lla { lsd -la @args }
    function global:tree { lsd --tree @args }
}
function global:update { winget upgrade --all }
if (Get-Command fastfetch -ErrorAction SilentlyContinue) { fastfetch }
