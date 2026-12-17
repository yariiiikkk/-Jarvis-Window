param([string]$Pyw)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$desktop = [Environment]::GetFolderPath('Desktop')
if (-not $Pyw -or -not (Test-Path $Pyw)) { $Pyw = Join-Path $root 'venv\Scripts\pythonw.exe' }
$script = Join-Path $root 'jarvis.pyw'

$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path $desktop 'Jarvis.lnk'))
$lnk.TargetPath = $Pyw
$lnk.Arguments = '"' + $script + '"'
$lnk.WorkingDirectory = $root
$lnk.Description = 'Jarvis voice assistant'
$lnk.Save()

$bat = "@echo off`r`nstart `"`" `"$Pyw`" `"$script`"`r`n"
Set-Content -Path (Join-Path $desktop 'Jarvis.bat') -Value $bat -Encoding ASCII
Write-Host "Shortcuts created on: $desktop (python: $Pyw)"
