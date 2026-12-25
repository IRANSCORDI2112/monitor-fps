# Monitor FPS

Overlay leve para Windows que mostra, por cima do jogo, FPS, latência e os dados de GPU e CPU.

## O que ele mostra

- FPS e latência
- Uso, temperatura, hot spot e consumo da GPU e da CPU
- Tempo de GPU e de CPU por quadro

Os quadros são lidos pelo ETW do Windows, por meio do PresentMon, sem tocar no processo do jogo. A captura só fica ligada enquanto o painel está visível.

## Instalação

1. Baixe o repositório em **Code > Download ZIP** e extraia.
2. Abra o PowerShell na pasta extraída e execute:

```powershell
powershell -ExecutionPolicy Bypass -File .\instalar.ps1
```

Para abrir junto com o Windows, acrescente `-IniciarComWindows`.

O instalador pede permissão de administrador e então:

- instala o driver PawnIO, se ainda não existir (necessário para ler a temperatura da CPU);
- copia o programa para `C:\Program Files\MonitorFPS`;
- cria uma tarefa agendada que abre o programa como administrador;
- cria um atalho na área de trabalho.

## Uso

- **Ctrl + F10** mostra ou oculta o painel.
- O ícone perto do relógio permite trocar a tecla de atalho, mudar a posição, mover o painel com o mouse e sair.

## Desinstalação

```powershell
powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1
```

O driver PawnIO permanece, pois outros programas podem usá-lo. Para removê-lo, use Configurações > Aplicativos.

## Compilação

O código está em `src/MonitorFPS.cs`. O script abaixo usa o compilador C# do .NET Framework que já vem no Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\src\compilar.ps1
```

## Componentes de terceiros

A pasta `app` inclui componentes de outros autores. Veja [TERCEIROS.md](TERCEIROS.md).
