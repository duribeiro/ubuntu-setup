# Windows Productivity Setup

A implementação Windows foi integrada à branch principal junto com o setup Linux/macOS.

Requer PowerShell 7 e winget. Use primeiro:

```powershell
./setup.ps1 -DryRun
./setup.ps1
```

A aparência é opcional: `./setup.ps1 -ConfigureTerminal` instala FiraCode Nerd Font e configura Dracula no Windows Terminal, com backup. Os aliases e funções pessoais são preservados fora do bloco gerenciado. A arquitetura vem do sistema operacional e é enviada ao winget.

Veja [README.md](README.md) para ferramentas, limitações, opções de perfil/Terminal e validação. O [plano Windows original](docs/windows-original-plan.md) foi preservado como histórico; o [plano consolidado](PLAN.md) descreve a entrega atual.
