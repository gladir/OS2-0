# EXEMPLE.PS1 - quelques usages de Zero PowerSheller
#   .\EXEMPLE.PS1            (depuis C:\ZPSHELL)

Write-Host "Zero PowerSheller - exemples" -ForegroundColor Yellow

# 1. Les dix plus gros programmes du disque C:
Get-ChildItem C:\*.EXE |
    Sort-Object Length -Descending |
    Select-Object -First 10 Name, @{ Name = 'Ko'; Expression = { [math]::Round($_.Length / 1KB) } } |
    Format-Table -AutoSize

# 2. Processus en cours
Get-Process | Sort-Object WS -Descending | Select-Object -First 5 | Format-Table

# 3. Une fonction avec parametres
function Get-Carre {
    param([int]$De = 1, [int]$A = 5)
    foreach ($i in $De..$A) { [pscustomobject]@{ Nombre = $i; Carre = $i * $i } }
}
Get-Carre -A 6

# 4. Espace libre des lecteurs
Get-PSDrive -PSProvider FileSystem

# 5. Un service Web (JSON) : decommentez et changez l'adresse
# $meteo = Invoke-RestMethod http://10.0.2.2:8765/donnees.json
# $meteo | Format-List
