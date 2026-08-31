<div align="center">
  <img src="https://upload.wikimedia.org/wikipedia/commons/0/01/Windows_logo_-_2012_%28dark_blue%29.svg" alt="Windows Logo" width="90">

  # 🚀 Windows Productivity Setup

  **O espelho do `setup.sh` do Ubuntu para Windows: transforma o seu terminal em um ambiente de desenvolvimento produtivo, com tema, fonte e atalhos, em questão de minutos.**

  [![PowerShell](https://img.shields.io/badge/Language-PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](setup.ps1)
  [![Windows](https://img.shields.io/badge/Platform-Windows-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#)
  [![Oh My Posh](https://img.shields.io/badge/Shell-Oh%20My%20Posh-7c5cff?style=for-the-badge&logo=powershell&logoColor=white)](#)
  [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

  <p>
    <a href="#-sobre-o-projeto">Recursos</a> •
    <a href="#%EF%B8%8F-instalação-rápida">Instalação</a> •
    <a href="#-ferramentas-inclusas">Ferramentas</a>
  </p>
</div>

---

## 💡 Sobre o Projeto

Este repositório fornece, além do original para Ubuntu, um script *plug-and-play* (`setup.ps1`) que replica no **Windows** o mesmo ambiente produtivo: o "Zsh" do Ubuntu vira **Oh My Posh** no PowerShell, o `lsd` e seus aliases ficam idênticos, e a navegação rápida (`fzf`, `zoxide`), o `bat` colorido, o `fastfetch` e o autocomplete por histórico são instalados e configurados de forma automática e idempotente.

Ele espelha exatamente a configuração que já existe no terminal de quem usa este setup: **Oh My Posh** (tema `json`), **FiraCode Nerd Font** e o tema **Dracula** no Windows Terminal.

---

## ✨ Recursos

- ⚡ **Zero Interação:** Instala silenciosamente os binários que faltam via `winget` (mesma versão LTS dos pacotes do Ubuntu).
- 🎨 **Terminal Lindo:** Prompt poderoso com **Oh My Posh** (paralelo do Oh My Zsh), fonte **FiraCode Nerd Font** e tema **Dracula** no Windows Terminal.
- 🧠 **Smart CLI:** Autocompletar interativo liderado pelo seu histórico com **PSReadLine** (`Ctrl+R` + `Tab`), espelho dos plugins de autosuggestion e syntax-highlighting.
- 🔍 **Navegação Suprema:** `fzf` para buscar no histórico num piscar de olhos, e `zoxide` para pular para diretórios com poucas letras.

---

## 📦 Ferramentas Inclusas

O script garante automaticamente os seguintes itens na sua máquina:

| Categoria | Stack |
| :--- | :--- |
| **Sistema & Base** | `winget` (App Installer), `git`, `Windows Terminal` |
| **Shell & Core** | **PowerShell 7** + **Oh My Posh** (paralelo do Oh My Zsh) |
| **Prompt & Ícones** | tema `json.omp.json`, `posh-git`, `Terminal-Icons` |
| **Programação** | **Node.js LTS** e `npm` (se ainda não instalados, via winget) |
| **Substituições Modernas** | `lsd` (ls com ícones), `bat` (cat com cores) |
| **Navegação Rápida** | `fzf`, `zoxide`, `fastfetch` |
| **Tema & Fonte** | **Dracula** + **FiraCode Nerd Font** no Windows Terminal |

---

## ⚙️ Instalação Rápida

Abra o **PowerShell 7** e rode os comandos abaixo passo-a-passo:

```powershell
# 1. Clone este repositório:
git clone https://github.com/duribeiro/ubuntu-setup.git

# 2. Acesse a pasta do projeto:
cd ubuntu-setup

# 3. Inicie a mágica (política de execução liberada para a sessão):
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

> **Aviso:** O script instala pacotes via `winget` e atualiza o seu `$PROFILE` e o `settings.json` do Windows Terminal. Antes de qualquer alteração ele cria um backup com timestamp (`.backup-setup-AAAAAMMDD-HHMMSS`), então nada é sobrescrito sem resguardo.
>
> Ao final, **feche o terminal e abra um novo** para que a fonte, o tema, o prompt e os atalhos surtam efeito definitivo!

---

## ⌨️ Aliases Produtivos

Como extra, o `setup.ps1` injeta no seu `$PROFILE` os mesmos atalhos do `~/.zshrc` do Ubuntu:

| Comando | Executará por trás | O que faz de verdade |
| :--- | :--- | :--- |
| `update` | `winget upgrade --all` | Atualiza todos os aplicativos instalados. |
| `ls` | `lsd` | Lista os arquivos coloridos em blocos com ícones. |
| `ll` | `lsd -l` | Lista verticalmente com dono e permissões. |
| `la` | `lsd -a` | Lista todos os arquivos, incluindo os ocultos. |
| `lla`| `lsd -la` | Lista todos os arquivos verticalmente com permissões. |
| `tree`| `lsd --tree` | Mostra a árvore hierárquica ramificada das pastas. |
| `z` | `zoxide` | Pula rapidamente para diretórios usados. |
| `cat`| `bat` | Exibe arquivos com cores e numeração de linha. |
| `Ctrl+R` | `fzf` + PSReadLine | Busca comandos no histórico interativamente. |

> Seus aliases e funções que já existem no `$PROFILE` (como os atalhos `g`, `..` e as funções de SSH) são **preservados**: o script apenas acrescenta o bloco produtivo no final do arquivo.

---

## 🔁 Reutilização

O script é **idempotente**: rodar de novo não duplica nada nem quebra configuração. Se o bloco produtivo já existir no perfil, ele não é reaplicado.

<br>

<div align="center">
  <sub>Criado de dev para dev. 💙</sub>
</div>
