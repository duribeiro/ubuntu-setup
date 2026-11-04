# Plano: branch `windows-setup` para duribeiro/ubuntu-setup

## Objetivo
Produzir o espelho Windows do `setup.sh` do repo `ubuntu-setup`, reproduzindo o mesmo
ambiente produtivo que a máquina Windows do usuário já tem hoje (tema, fonte, path, apps),
mas de forma **automatizada e idempotente**, sem quebrar nada do que existe.

## Decisões confirmadas com o usuário
1. Script instala automaticamente o que falta (fzf, zoxide, bat, aliases, fastfetch+PSReadLine, tema, fonte).
2. Instala `lsd` (mesmo binário do Ubuntu) para os aliases ls/ll/la/lla/tree ficarem fiéis ao repo.
3. O entregável só EXISTE na branch; NAO roda agora na máquina do usuário (zero risco ao ambiente vivo).

## Ambiente real medido (Windows da máquina, Não é suposição)
- PowerShell 7.6.5, Windows Terminal 1.24
- Oh My Posh 24.8.0 instalado em `%LOCALAPPDATA%\Programs\oh-my-posh\bin\oh-my-posh.exe` (o "Zsh impostor")
- Tema Oh My Posh usada: `json.omp.json` (via `$env:POSH_THEMES_PATH`)
- Windows Terminal: colorScheme `Dracula`, fonte `FiraCode Nerd Font` (weight medium), defaultProfile = PowerShell 7
- Fonte instalada: Fira Code Nerd Font (variantes FiraCodeNerdFont-*) em `%LOCALAPPDATA%\Microsoft\Windows\Fonts`
- Perfil PowerShell em `D:\Eduardo Ribeiro\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`
  - posh-git, Terminal-Icons, aliases `g`->git, `..`->cd..
  - funcoes ssh: kali, server, oracle
- Instalado via winget: fastfetch 2.67.1, Git 2.55.0.3, GitHub CLI 2.98.0, Node.js 24.19.0, Oh My Posh (winget JanDeDobbeleer.OhMyPosh)
- Nao instalado (gap que o script cobre): fzf, zoxide, bat, lsd
- PSReadLine (History/autosuggest) esta comentado no perfil (nao ativo)

## Mapeamento Ubuntu -> Windows
| Ubuntu setup            | Paralelo Windows                     | Estado hoje |
|-------------------------|--------------------------------------|-------------|
| Zsh + Oh My Zsh + tema  | Oh My Posh + tema json               | OK (instalado) |
| lsd + aliases ls..tree  | lsd (a instalar) + aliases           | falta lsd    |
| fzf (Ctrl+R historico)  | fzf + PSReadLine History             | falta        |
| zoxide                  | zoxide (comando `z`)                 | falta        |
| bat (cat colorido)      | bat + alias                          | falta        |
| fastfetch no boot       | fastfetch no boot do perfil          | instalado, nao ativo |
| syntax highlight/autosugg | PSReadLine (History+MenuComplete)  | comentado    |
| Node.js LTS + npm       | Node.js 24                           | OK           |
| fonte/tema terminal     | FiraCode Nerd Font + Dracula         | OK           |
| aliases update/ls/...   | aliases (ls/lsd, z, cat->bat, update) | parcial    |

## Recurso/rede
- Para instalacao via winget o script usa os ids:
  - `junegunn.fzf`, `ajeetdsouza.zoxide`, `sharkdp.bat`, `lsd-rs.lsd`
- fastfetch e Oh My Posh, fonte e Windows Terminal: apenas garante config (nao reinstala)
- Fonte FiraCode Nerd: instala apenas se nao estiver presente (via winget `DEVCOM.FiraCode` ou fallback de download)

## Branch e entrega
- Branch: `windows-setup`
- Arquivos:
  - `setup.ps1` (script principal, idempotente, com backup do $PROFILE e settings.json)
  - `README.md` atualizado com secao Windows (ou `README-WINDOWS.md`)
  - `assets\Microsoft.PowerShell_profile.ps1` (perfil de referencia que o script injeta)
  - `assets\settings.json` (schema Windows Terminal de referencia)
- Push via gh (autenticado como duribeiro)

## Validacao
- Valida sintaxe: `pwsh -NoProfile -Command "[scriptblock]::Create((Get-Content setup.ps1 -Raw))"` e AST parser.
- NAO roda instalacao na maquina do usuario.

## Checklist final (apos tudo)
- [x] Branch criada a partir de main
- [x] setup.ps1 sintaticamente valido (0 erros no parser AST)
- [x] Reservou o perfil e settings atuais sem sobrescrever (preserva conteudo, backup com timestamp)
- [x] Push da branch concluido
- [x] Repo principal intacto (main nao alterada, ultimo commit 0aad503)

## Resultado (execucao)
- Branch: `windows-setup` (c7e1a35), push concluido em 30/08/2026
- URL: https://github.com/duribeiro/ubuntu-setup/tree/windows-setup
- Arquivos: setup.ps1 (233 linhas), README-WINDOWS.md
- Validacao: parser PowerShell retornou "SINTAXE OK - 0 erros"

