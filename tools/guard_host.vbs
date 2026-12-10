' Lance guard_host.ps1 sans aucune fenetre (la tache planifiee appelle wscript.exe).
' PowerShell seul affiche une console qui clignote toutes les 5 min : wscript, non.
Dim shell, fso, base
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
base = fso.GetParentFolderName(WScript.ScriptFullName)
shell.Run "powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & base & "\guard_host.ps1""", 0, True
