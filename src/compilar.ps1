# Recompila o MonitorFPS.exe usando o compilador que ja vem no Windows.
$app = Join-Path (Split-Path $PSScriptRoot) 'app'
$net = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319'
& "$net\csc.exe" /nologo /codepage:65001 /target:winexe /platform:x64 /optimize+ `
  "/out:$app\MonitorFPS.exe" "/win32manifest:$PSScriptRoot\app.manifest" `
  "/lib:$net,$net\WPF" /r:PresentationFramework.dll /r:PresentationCore.dll /r:WindowsBase.dll /r:System.Xaml.dll `
  /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Core.dll "/r:$app\LibreHardwareMonitorLib.dll" `
  "$PSScriptRoot\MonitorFPS.cs"
