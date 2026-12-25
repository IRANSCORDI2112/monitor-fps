# Instala o Monitor FPS. Pede permissao de administrador (UAC) uma unica vez.
param([switch]$IniciarComWindows, [string]$Relatorio = "$env:TEMP\MonitorFPS-instalacao.txt")
$ErrorActionPreference = 'Stop'

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Relatorio `"$Relatorio`""
    if ($IniciarComWindows) { $a += ' -IniciarComWindows' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $a -Wait
    if (Test-Path $Relatorio) { Get-Content $Relatorio -Encoding UTF8 }
    return
}

$log = New-Object Collections.Generic.List[string]
try {
    $origem = Join-Path $PSScriptRoot 'app'
    # Program Files: um programa que roda como administrador nao pode ficar em pasta que qualquer processo altera.
    $destino = Join-Path $env:ProgramFiles 'MonitorFPS'

    # 1. Driver PawnIO, so se faltar, e so se a assinatura for valida.
    if (Get-Service PawnIO -ErrorAction SilentlyContinue) { $log.Add('PawnIO: ja instalado') }
    else {
        $setup = Join-Path $origem 'PawnIO_setup.exe'
        if ((Get-FileHash $setup).Hash -ne '1F519A22E47187F70A1379A48CA604981C4FCF694F4E65B734AAA74A9FBA3032') { throw 'Instalador do PawnIO alterado.' }
        $p = Start-Process $setup -ArgumentList '-install', '-silent' -Wait -PassThru
        $log.Add("PawnIO: codigo $($p.ExitCode) (0 = ok, 3010 = reiniciar o PC)")
    }

    # 2. Arquivos
    Get-Process MonitorFPS, PresentMon -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$destino\*" } |
        ForEach-Object { $_.Kill(); [void]$_.WaitForExit(5000) }
    Start-Sleep -Milliseconds 500
    New-Item -ItemType Directory -Force $destino | Out-Null
    Copy-Item "$origem\*" $destino -Force
    $exe = Join-Path $destino 'MonitorFPS.exe'

    # 3. Tarefa que abre o programa elevado sem pedir UAC toda vez
    $usuario = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $t = @{
        TaskName  = 'MonitorFPS'
        Action    = New-ScheduledTaskAction -Execute $exe -WorkingDirectory $destino
        Principal = New-ScheduledTaskPrincipal -UserId $usuario -LogonType Interactive -RunLevel Highest
        Settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
        Force     = $true
    }
    if ($IniciarComWindows) { $t.Trigger = New-ScheduledTaskTrigger -AtLogOn -User $usuario }
    Register-ScheduledTask @t | Out-Null
    $log.Add("Tarefa: criada (iniciar com o Windows: $IniciarComWindows)")

    # 4. Atalho na area de trabalho
    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Monitor FPS.lnk'))
    $lnk.TargetPath = "$env:WINDIR\System32\schtasks.exe"
    $lnk.Arguments = '/run /tn MonitorFPS'
    $lnk.IconLocation = "$env:WINDIR\System32\imageres.dll,144"
    $lnk.WindowStyle = 7
    $lnk.Save()

    # 5. Confere os sensores e abre
    $dump = Join-Path $destino 'sensores.txt'
    Start-Process $exe -ArgumentList '--dump', "`"$dump`"" -Wait
    $log.Add((Get-Content $dump -Encoding UTF8 -Raw))
    Start-Process $exe -ArgumentList '--shot', "`"$destino\painel.png`"" -Wait
    Start-ScheduledTask -TaskName MonitorFPS
    $log.Add('Instalacao concluida')
}
catch { $log.Add("ERRO: $($_.Exception.Message)") }
$log | Out-File $Relatorio -Encoding utf8
