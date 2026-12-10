# Garde-fou : si Macro Deck n'est plus lance (plantage, fermeture par erreur), la tablette
# affiche « PC injoignable » et le deck reste noir jusqu'au prochain redemarrage du PC.
# Ce script relance le host en arriere-plan, sans fenetre devant.
#
# Lance par la tache planifiee « Macro Deck - garde » (au logon, puis toutes les 5 min).
# Desactiver : schtasks /delete /tn "Macro Deck - garde" /f
# Ne jamais appeler powershell.exe directement dans la tache : une console clignote
# toutes les 5 min a l'ecran. La tache appelle wscript.exe sur guard_host.vbs.
#
# Usage manuel : powershell -NoProfile -ExecutionPolicy Bypass -File guard_host.ps1

$ErrorActionPreference = 'Continue'
$log = Join-Path $PSScriptRoot 'guard_host.log'

function Write-Log([string]$message) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $message
    Add-Content -Path $log -Value $line -Encoding utf8
}

if (Get-Process MacroDeck -ErrorAction SilentlyContinue) {
    exit 0
}

$exe = Join-Path $env:LOCALAPPDATA 'Macro Deck\MacroDeck.exe'
if (-not (Test-Path $exe)) {
    Write-Log "host introuvable : $exe"
    exit 1
}

if (-not ("Win.Window" -as [type])) {
    Add-Type -Namespace Win -Name Window -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr handle, int command);
'@
}

Start-Process -FilePath $exe -ArgumentList '--autostart', '--minimized'
Write-Log 'host absent : relance par le garde-fou'

# La fenetre apparait malgre --minimized : on la cache des qu'elle se montre, pendant
# 30 s (le reste du temps le host est deja la, ce script ne fait rien).
for ($i = 0; $i -lt 15; $i++) {
    Start-Sleep -Seconds 2
    Get-Process MacroDeck -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        ForEach-Object { [void][Win.Window]::ShowWindow($_.MainWindowHandle, 6) }  # 6 = SW_MINIMIZE
}
exit 0
