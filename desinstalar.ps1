# Remove o Monitor FPS. O driver PawnIO fica, pois outros programas podem usa-lo
# (para remover: Configuracoes > Aplicativos > PawnIO).
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Wait
    return
}
$destino = Join-Path $env:ProgramFiles 'MonitorFPS'
Get-Process MonitorFPS, PresentMon -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$destino\*" } | Stop-Process -Force
Unregister-ScheduledTask -TaskName MonitorFPS -Confirm:$false -ErrorAction SilentlyContinue
Remove-Item $destino -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Monitor FPS.lnk') -ErrorAction SilentlyContinue
