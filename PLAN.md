# Plano consolidado e resultado — Productivity Setup

## Origem e escopo

Pedido: finalizar a configuração inicial de produtividade e detectar sistema operacional e arquitetura antes de instalar. A pesquisa encontrou o plano Windows em `D:\Windows-share\ubuntu-setup-plan\PLAN.md`, preservado em `docs/windows-original-plan.md`. Não foi encontrado outro documento de requisitos no servidor nos diretórios inspecionados. A abrangência Linux/macOS foi definida a partir do pedido atual e está explicitada no README, sem atribuí-la ao plano histórico.

Na Oracle, `main` estava cinco commits à frente de `origin/main` (até `1209cee`). No GitHub, a branch `windows-setup` terminava em `6dd535d`. Os dois históricos foram integrados sem descartar os commits anteriores.

## Concluído nesta entrega

- [x] Confirmar SSH da máquina autorizada à Oracle.
- [x] Recuperar os cinco commits locais da Oracle e integrar Windows à main.
- [x] Detectar SO, distribuição Linux, arquitetura e gerenciador antes de instalar.
- [x] Implementar apt/dnf/pacman/zypper/apk/Homebrew e encaminhamento Windows para winget.
- [x] Rejeitar plataformas desconhecidas antes de alterações.
- [x] Adicionar simulação sem instalações, backups ou edições de perfil.
- [x] Preservar personalizações e atualizar blocos gerenciados com backups e idempotência.
- [x] Corrigir arquitetura do Windows sob emulação, escopo das funções, integração zoxide e Ctrl+R.
- [x] Tornar fonte/tema Windows opcionais, com esquema Dracula completo e backup do JSON.
- [x] Corrigir inicialização fnm; adaptar linguagens e restringir Docker às plataformas implementadas.
- [x] Documentar comandos, limitações, alterações de comportamento e decisões históricas.
- [x] Criar testes de detecção/erros e preservação de perfis, além de workflow de CI.

## Evidências locais (2026-11-04)

- Oracle: Ubuntu 24.04.5 LTS / aarch64; `bash setup.sh --dry-run` identifica linux/ubuntu/arm64/apt e imprime o plano sem alterações.
- `python3 -m unittest discover -s tests -v`: seis testes aprovados, incluindo 14 combinações simuladas de distro/arquitetura, cinco fluxos de linguagens, execução principal com instaladores simulados e falha obrigatória, rejeição de SO/distro/arquitetura desconhecidos, preservação de perfil, backups e repetição idempotente.
- Bash: sintaxe validada no principal e nos extras. Zsh: perfil validado com `zsh -n`.
- Windows x64: DryRun e WhatIf executados; testes reais em arquivos temporários aprovados para perfis, backups, atualizações, bloco inválido, JSONC, preservação de perfis do Terminal e idempotência. Todos os arquivos PowerShell passam no parser.

## Limites de validação e evolução

Instalações completas em máquinas limpas não foram executadas nesta entrega. Os testes simulados verificam roteamento e comandos, não disponibilidade de cada pacote em toda versão de distribuição. CI também valida scripts sem instalar a stack completa. O README registra essa distinção.

Ficam como evolução, sem alegação de entrega: provisionar VMs limpas para testes reais de cada família/arquitetura, ampliar plataformas fora da matriz, e oferecer rollback de pacotes. Nas distribuições empresariais podem ser necessários repositórios adicionais; o script não os habilita automaticamente. Não é necessário instalar esta stack no servidor de produção para publicar as melhorias do repositório.

## Publicação e CI

Publicação da implementação: `1faa5f0` na `main`; cópia da Oracle sincronizada por fast-forward. Workflow [41906030322](https://github.com/duribeiro/ubuntu-setup/actions/runs/41906030322) concluído com sucesso nos três executores: Ubuntu, macOS e Windows. No macOS houve também execução real do dry-run com Homebrew; os testes de distribuições permanecem simulados. Nenhum job instala a stack completa.
