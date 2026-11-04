#requires -Version 7.0
<#
.SYNOPSIS
    Windows Productivity Setup - espelho do setup.sh do repositório ubuntu-setup

.DESCRIPTION
    Automatiza a configuracao do terminal produtivo no Windows, reproduzindo o mesmo
    ambiente que o setup.sh cria no Ubuntu: Oh My Posh (tema), lsd + aliases, fzf,
    zoxide, bat, fastfetch no boot, PSReadLine (autosuggest/highlight), fonte Nerd
    Font e tema Dracula no Windows Terminal.

    O script e IDEMPOTENTE: rodar de novo nao quebra nada. Antes de editar o perfil
    PowerShell ($PROFILE) e o settings.json do Windows Terminal, cria um backup
    com timestamp.

.NOTES
    Autor: gerado a partir do setup.sh (ubuntu-setup) por assistente
    Requer: PowerShell 7+, winget, Windows Terminal
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

Write-Host @"
=============================================================
 Windows Productivity Setup (espelho do ubuntu-setup)
=============================================================
"@

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host "  - $Message" -ForegroundColor Cyan
}

function Test-Installed {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

# ------------------------------------------------------------------
# 0. Garantir que winget existe e detectar arquitetura do sistema
# ------------------------------------------------------------------
Write-Step "0. Verificando ambiente (arquitetura e winget)..."

# Arquitetura do SO (confiavel independente do processo ser 32 ou 64-bit)
$osBits        = if ([Environment]::Is64BitOperatingSystem) { 64 } else { 32 }
$osArch        = if ($osBits -eq 64) { 'x64' } else { 'x86' }
$procArchRaw   = "$env:PROCESSOR_ARCHITECTURE"   # AMD64, x86, ARM64
$procArchShort = switch ($procArchRaw) {
    'AMD64'  { 'x64' }
    'ARM64'  { 'arm64' }
    default  { $procArchRaw.ToLower() }
}
$procBits = if ([Environment]::Is64BitProcess) { 64 } else { 32 }

Write-Host "    Sistema operacional : $osArch ($osBits-bit)"
Write-Host "    Processador         : $procArchShort ($procBits-bit processo)"

if ($procArchShort -eq 'arm64') {
    Write-Warning "    Arquitetura ARM64 detectada. Nem todos os pacotes CLI (lsd, fzf, bat, zoxide) possuem variante estavel via winget; o script seguira mesmo assim e avisara por pacote se falhar."
}

if ($procBits -eq 32 -and $osBits -eq 64) {
    Write-Warning "    Este PowerShell e 32-bit em um SO 64-bit. Os binarios instalados via winget (64-bit) podem nao aparecer no PATH desta sessao. Abra o PowerShell 7 (x64) para usar as ferramentas."
}

if (-not (Test-Installed 'winget')) {
    throw "winget nao encontrado. Instale o App Installer da Microsoft Store para continuar."
}

# ------------------------------------------------------------------
# 1. Instalar/garantir ferramentas de produtividade via winget
# ------------------------------------------------------------------
Write-Step "1. Instalando/garantindo ferramentas (fzf, zoxide, bat, lsd)..."
$wingetMap = @{
    'fzf'         = 'junegunn.fzf'
    'zoxide'      = 'ajeetdsouza.zoxide'
    'bat'         = 'sharkdp.bat'
    'lsd'         = 'lsd-rs.lsd'
}

foreach ($name in $wingetMap.Keys) {
    if (Test-Installed $name) {
        Write-Host "    [OK] $name ja instalado."
        continue
    }
    Write-Host "    Instalando $name ($($wingetMap[$name]))..."
    winget install --id $wingetMap[$name] --silent --accept-package-agreements --accept-source-agreements
    if (-not (Test-Installed $name)) {
        Write-Warning "    Falha ao instalar $name. Continuando mesmo assim..."
    }
}

# ------------------------------------------------------------------
# 2. Oh My Posh (paralelo do Oh My Zsh + tema)
# ------------------------------------------------------------------
Write-Step "2. Garantindo Oh My Posh..."
if (-not (Test-Installed 'oh-my-posh')) {
    winget install --id JanDeDobbeleer.OhMyPosh --silent --accept-package-agreements --accept-source-agreements
}
if (-not (Test-Installed 'oh-my-posh')) {
    Write-Warning "    Oh My Posh nao encontrado no PATH. Use um novo terminal ou ajuste o PATH manualmente."
}

# ------------------------------------------------------------------
# 3. Garantir fonte FiraCode Nerd Font (para o tema renderizar os icones)
# ------------------------------------------------------------------
Write-Step "3. Verificando fonte FiraCode Nerd Font..."
$fontDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$hasNerd = Test-Path (Join-Path $fontDir 'FiraCodeNerdFont-Regular.ttf')
if (-not $hasNerd) {
    Write-Host "    Instalando fonte FiraCode Nerd Font..."
    winget install --id DEVCOM.FiraCode --silent --accept-package-agreements --accept-source-agreements 2>$null
    if (-not (Test-Path (Join-Path $fontDir 'FiraCodeNerdFont-Regular.ttf'))) {
        Write-Warning "    Nao foi possivel confirmar a fonte. Instale a FiraCode Nerd Font manualmente."
    }
} else {
    Write-Host "    [OK] FiraCode Nerd Font ja instalada."
}

# ------------------------------------------------------------------
# 4. Backup do perfil PowerShell e settings do Windows Terminal
# ------------------------------------------------------------------
Write-Step "4. Criando backups antes de qualquer alteracao..."

$profilePath = $PROFILE
if (Test-Path $profilePath) {
    $bak = "$profilePath.backup-setup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $profilePath $bak
    Write-Host "    Backup do perfil: $bak"
} else {
    Write-Host "    Perfil nao existe ainda. Sera criado."
}

$wtSettings = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtSettings) {
    $wtBak = "$wtSettings.backup-setup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $wtSettings $wtBak
    Write-Host "    Backup do settings.json: $wtBak"
}

# ------------------------------------------------------------------
# 5. Escrever/atualizar o perfil PowerShell
# ------------------------------------------------------------------
Write-Step "5. Configurando o perfil PowerShell ($profilePath)..."

# Garante o diretorio do perfil
$profileDir = Split-Path $profilePath -Parent
New-Item -ItemType Directory -Path $profileDir -Force | Out-Null

# Bloco produtivo injetado (somente se ainda nao estiver presente)
$prodBlock = @'

# ====== [ windows-setup: produtividade (gerado) ] ======
# Prompt: Oh My Posh + posh-git + Terminal-Icons (paralelo ao Oh My Zsh)
if (Get-Command posh-git -ErrorAction SilentlyContinue) { Import-Module posh-git }
if (Get-Command Terminal-Icons -ErrorAction SilentlyContinue) { Import-Module -Name Terminal-Icons }
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $poshTheme = "$env:POSH_THEMES_PATH\json.omp.json"
    if (-not (Test-Path $poshTheme)) { $poshTheme = "$env:POSH_THEMES_PATH\robbyrussell.omp.json" }
    oh-my-posh init pwsh --config="$poshTheme" | Invoke-Expression
}

# Navegacao rapida: zoxide (paralelo ao zoxide do Ubuntu)
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    if (-not (Get-Command __zoxide_hook -ErrorAction SilentlyContinue)) {
        Invoke-Expression (zoxide init powershell)
    }
    Set-Alias z zoxide 2>$null
}

# PSReadLine: autosuggest por historico + syntax highlight (paralelo aos plugins zsh)
$psrOptions = @{
    HistorySearchCursorMovesToEnd          = $true
    PredictionSource                       = 'History'
    PredictionViewStyle                    = 'ListView'
    EditMode                               = 'Windows'
}
try {
    Set-PSReadLineOption @psrOptions
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
} catch { }

# Aliases produtivos (espelho do .zshrc do Ubuntu)
function Set-ProductivityAliases {
    if (Get-Command lsd -ErrorAction SilentlyContinue) {
        Set-Alias ls lsd -Option AllScope
        function ll  { lsd -l }
        function la  { lsd -a }
        function lla { lsd -la }
        function tree { lsd --tree }
    }
    if (Get-Command bat -ErrorAction SilentlyContinue) { Set-Alias cat bat -Option AllScope }
    function update { winget upgrade --all }
}
Set-ProductivityAliases

# Info do sistema no boot do terminal (paralelo ao fastfetch do Ubuntu)
if (Get-Command fastfetch -ErrorAction SilentlyContinue) { fastfetch }
# ====== fim windows-setup ======

'@

$existing = if (Test-Path $profilePath) { Get-Content $profilePath -Raw } else { '' }
if ($existing -match 'windows-setup: produtividade') {
    Write-Host "    Perfil ja contem o bloco produtivo. Nenhuma mudanca."
} else {
    # Preserva o conteudo original do usuario (aliases ssh, etc) e adiciona o bloco no fim
    $final = $existing.TrimEnd() + "`n" + $prodBlock
    Set-Content -Path $profilePath -Value $final -Encoding UTF8
    Write-Host "    Bloco produtivo adicionado ao perfil. Suas configuracoes anteriores foram preservadas."
}

# ------------------------------------------------------------------
# 6. Garantir tema Dracula + fonte FiraCode Nerd no Windows Terminal
# ------------------------------------------------------------------
Write-Step "6. Configurando Windows Terminal (tema Dracula + fonte FiraCode Nerd Font)..."

$wtDefault = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtDefault) {
    $j = Get-Content $wtDefault -Raw | ConvertFrom-Json
    if ($null -eq $j.profiles.defaults) { $j.profiles | Add-Member -NotePropertyName defaults -NotePropertyValue (@{}) -Force }
    if ($null -eq $j.profiles.defaults.font) { $j.profiles.defaults | Add-Member -NotePropertyName font -NotePropertyValue (@{}) -Force }

    if ($j.profiles.defaults.font.face -ne 'FiraCode Nerd Font') {
        $j.profiles.defaults.font.face = 'FiraCode Nerd Font'
        Write-Host "    Fonte definida: FiraCode Nerd Font"
    }
    if ($j.profiles.defaults.colorScheme -ne 'Dracula') {
        $j.profiles.defaults.colorScheme = 'Dracula'
        Write-Host "    Tema definido: Dracula"
    }
    $j | ConvertTo-Json -Depth 20 | Set-Content -Path $wtDefault -Encoding UTF8
    Write-Host "    [OK] settings.json atualizado."
} else {
    Write-Warning "    settings.json do Windows Terminal nao encontrado. Nenhuma alteracao nele."
}

# ------------------------------------------------------------------
# 7. Resumo final
# ------------------------------------------------------------------
Write-Host ""
Write-Host "============================================================="
Write-Host " Setup Completo! "
Write-Host " Feche e reabra o terminal para carregar tema, fonte e atalhos."
Write-Host "============================================================="
Write-Host " Comandos novos:"
Write-Host "   z <pasta>      -> pulo rapido (zoxide)"
Write-Host "   Ctrl+R         -> busca no historico (fzf + PSReadLine)"
Write-Host "   ll / la / lla  -> listagem com icones (lsd)"
Write-Host "   tree           -> arvore de diretorios (lsd)"
Write-Host "   cat            -> visualizacao colorida (bat)"
Write-Host "   update         -> atualiza pacotes (winget upgrade --all)"
