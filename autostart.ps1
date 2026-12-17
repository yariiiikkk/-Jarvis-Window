param([switch]$Remove)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$startup = [Environment]::GetFolderPath('Startup')
$lnkPath = Join-Path $startup 'Jarvis.lnk'
if ($Remove) {
    if (Test-Path $lnkPath) { Remove-Item $lnkPath; Write-Host 'Autostart removed.' } else { Write-Host 'Autostart was not enabled.' }
    exit
}
$ws = New-Object -ComObject WScript.Shell
$pyw = Join-Path $root 'venv\Scripts\pythonw.exe'
$desk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Jarvis.lnk'
if (-not (Test-Path $pyw) -and (Test-Path $desk)) { $pyw = $ws.CreateShortcut($desk).TargetPath }
$lnk = $ws.CreateShortcut($lnkPath)
$lnk.TargetPath = $pyw
$lnk.Arguments = '"' + (Join-Path $root 'jarvis.pyw') + '" --minimized'
$lnk.WorkingDirectory = $root
$lnk.Save()
Write-Host "Autostart enabled: $lnkPath"
