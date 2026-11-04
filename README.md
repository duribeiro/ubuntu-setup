# Productivity Setup (Linux, macOS e Windows)

Configuração de terminal com detecção de sistema, distribuição, arquitetura e gerenciador de pacotes. Integra as melhorias que estavam apenas na Oracle e a antiga branch `windows-setup`.

## Uso

```sh
git clone https://github.com/duribeiro/ubuntu-setup.git
cd ubuntu-setup
bash setup.sh --dry-run       # mostra o plano, sem instalar ou editar o perfil
bash setup.sh                 # instala ferramentas e configura zsh
```

Windows: PowerShell 7 e winget (App Installer) devem existir previamente.

```powershell
./setup.ps1 -DryRun
./setup.ps1                   # ferramentas + bloco no perfil CurrentUserAllHosts
./setup.ps1 -ConfigureTerminal # também instala FiraCode Nerd Font e aplica Dracula
```

No Git Bash/MSYS, `bash setup.sh` encaminha para PowerShell. WSL é detectado como Linux e configura o ambiente Linux, separado do Windows.

## Plataformas e limites

| Sistema | Gerenciador | Situação de validação desta entrega |
|---|---|---|
| Ubuntu / Debian e derivados listados no detector | apt | Simulação real na Oracle Ubuntu 24.04 ARM64; fluxos simulados x64/ARM64 |
| Fedora / RHEL / Rocky / Alma / CentOS | dnf | Fluxos simulados; pacotes dependem da versão e dos repositórios habilitados |
| Arch / Manjaro / EndeavourOS | pacman | Fluxos simulados; sincronização exige upgrade completo para evitar atualização parcial |
| openSUSE / SLES | zypper | Fluxos simulados; disponibilidade depende dos repositórios |
| Alpine | apk | Fluxos simulados; instalar bash antes de executar |
| macOS | Homebrew | Fluxos simulados; Homebrew deve estar instalado e não pode rodar como root |
| Windows | winget | DryRun/WhatIf reais em x64 e testes de configuração em arquivos temporários |

Linux reconhece amd64, arm64, armhf, x86, ppc64le, riscv64 e s390x e usa pacotes nativos do sistema. macOS reconhece Intel e Apple Silicon. Windows usa a arquitetura real do SO (`RuntimeInformation.OSArchitecture`), inclusive quando o processo usa emulação, e passa `--architecture` ao winget.

Detectar uma arquitetura não garante que todos os fornecedores publiquem pacotes para ela. Plataformas desconhecidas param antes de alterar o sistema. Não há promessa de compatibilidade com todo sistema operacional existente. Instalação completa em máquinas limpas de cada plataforma ainda não foi validada.

## Ferramentas

Linux/macOS: Git, compiladores (Linux), curl/wget, nano, Zsh/Oh My Zsh, autosuggestions/syntax highlighting, fzf, zoxide, bat, fd, ripgrep, Node/npm e Python. `gh`, `eza`, `delta`, `tealdeer` e `fastfetch` são opcionais no Linux: a ausência no repositório é avisada. No macOS são fórmulas Homebrew.

Windows: Git, GitHub CLI, Node LTS, fzf, zoxide, bat, lsd, ripgrep, fd, fastfetch e Oh My Posh. PSReadLine integra previsão por histórico, Tab e Ctrl+R com fzf; `z` é a função gerada pelo zoxide. `ll`, `la`, `lla` e `tree` encaminham argumentos. `cat` conserva o comportamento do PowerShell; use `bat` para visualização colorida.

A versão de Node no Linux/macOS é a disponível no gerenciador. Para escolher a LTS mais recente, use o extra fnm e depois `fnm install --lts`. O setup não adiciona repositórios NodeSource nem PPAs de terceiros automaticamente.

## Preservação e opções

- Perfis existentes são preservados fora de um bloco delimitado. Há backup com timestamp antes de cada alteração; repetir o mesmo conteúdo não duplica blocos ou backups.
- Nenhuma configuração atual é aplicada só por baixar este repositório. Rode os scripts apenas quando desejar instalar.
- Linux/macOS: `--upgrade` atualiza os pacotes já instalados; `--change-shell` muda o shell de login. Ambos são opcionais. No Arch, a instalação já exige `pacman -Syu` para evitar atualização parcial.
- Windows: `-WhatIf` equivale à simulação; `-ProfilePath` permite escolher o perfil. `-ConfigureTerminal` altera a aparência com backup. `-TerminalSettingsPath` aceita um arquivo específico. A regravação JSON preserva valores e perfis, mas normaliza formatação e remove comentários JSONC.
- Configurações legadas sem os novos marcadores ficam preservadas. Revise inicializações duplicadas de Oh My Zsh/Oh My Posh em perfis antigos. Backups permitem restaurar arquivos manualmente; pacotes instalados não são removidos automaticamente.
- Falha em pacote obrigatório encerra a execução com erro. No Windows, todas as falhas são reportadas ao final e os pacotes já instalados são mantidos para a próxima tentativa.

## Extras explícitos

```sh
bash scripts/install-languages.sh --dry-run python go rust
bash scripts/install-languages.sh python rust
bash scripts/install-node-versions.sh --dry-run
bash scripts/install-node-versions.sh
# Abra zsh e execute: fnm install --lts
bash scripts/install-docker.sh --dry-run
bash scripts/install-docker.sh
bash scripts/install-gh-extras.sh  # autenticação interativa, se necessária
bash scripts/install-gh-extras.sh owner/extension
```

Docker extra suporta apenas Ubuntu/Debian, usa o repositório oficial correspondente e instala Compose. Não adiciona o usuário ao grupo docker automaticamente. Os extras não são executados pelo setup principal. O fnm usa o instalador oficial e inicialização executável correta; no Linux o extra aceita amd64/arm64/armhf com glibc, e rejeita Alpine e outras arquiteturas antes de baixar binários. O extra GitHub não instala extensões obsoletas por padrão.

O antigo agendamento tldr que já exista permanece intacto; novas instalações não criam cron automaticamente. Para atualizar o cache, execute `tldr --update`.

## Validação e plano

```sh
python3 -m unittest discover -s tests -v
bash setup.sh --dry-run
```

```powershell
./tests/test-windows.ps1
./setup.ps1 -DryRun
```

A integração contínua executa verificações no Ubuntu, macOS e Windows, sem instalar os pacotes do setup. Consulte [PLAN.md](PLAN.md) para o resultado e os limites e [plano Windows original](docs/windows-original-plan.md) para as decisões históricas.

Referências: [winget install](https://learn.microsoft.com/windows/package-manager/winget/install), [fontes Oh My Posh](https://ohmyposh.dev/docs/installation/fonts), [aparência Windows Terminal](https://learn.microsoft.com/windows/terminal/customize-settings/profile-appearance).
